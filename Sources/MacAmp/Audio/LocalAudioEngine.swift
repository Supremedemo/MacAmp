import Foundation
import AVFoundation
import Combine

/// Local file playback backed by AVAudioEngine so we can insert a real
/// 10-band parametric EQ between the file player and the output.
@MainActor
final class LocalAudioEngine: ObservableObject, PlaybackSource {

    // MARK: PlaybackSource plumbing

    @Published private(set) var state: PlaybackState = .stopped
    var statePublisher: AnyPublisher<PlaybackState, Never> { $state.eraseToAnyPublisher() }

    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    var timePublisher: AnyPublisher<(TimeInterval, TimeInterval), Never> {
        Publishers.CombineLatest($currentTime, $duration).eraseToAnyPublisher()
    }

    @Published private(set) var nowPlayingTitle: String = ""
    @Published private(set) var nowPlayingArtist: String?
    @Published private(set) var channelCount: UInt32 = 2
    @Published private(set) var sampleRateKHz: Int = 44
    @Published private(set) var bitrateKbps: Int = 0
    var nowPlayingPublisher: AnyPublisher<(String, String?), Never> {
        Publishers.CombineLatest($nowPlayingTitle, $nowPlayingArtist).eraseToAnyPublisher()
    }

    var volume: Float {
        get { mixer.outputVolume }
        set { mixer.outputVolume = max(0, min(1, newValue)) }
    }

    var balance: Float {
        get { playerNode.pan }
        set { playerNode.pan = max(-1, min(1, newValue)) }
    }

    // MARK: EQ

    let eq: AVAudioUnitEQ
    @Published var preampDB: Float = 0 {
        didSet { eq.globalGain = preampDB }
    }
    @Published var eqEnabled: Bool = true {
        didSet { eq.bypass = !eqEnabled }
    }
    /// Source of truth for the EQ sliders — kept in the engine (not the view)
    /// so toggling the EQ panel open/closed doesn't reset displayed gains.
    @Published private(set) var bandGains: [Float] = Array(repeating: 0, count: winampEQFrequencies.count)

    // MARK: Playlist callbacks (wired by PlaylistPlayer)

    var onTrackFinished: (() -> Void)?

    // MARK: Engine internals

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let mixer: AVAudioMixerNode
    private var audioFile: AVAudioFile?
    private var sampleRate: Double = 44100
    private var seekOffset: TimeInterval = 0
    private var playbackStartHostTime: AVAudioTime?
    private var displayTimer: Timer?
    private var currentURL: URL?

    init() {
        eq = AVAudioUnitEQ(numberOfBands: winampEQFrequencies.count)
        mixer = engine.mainMixerNode

        for (index, band) in eq.bands.enumerated() {
            band.filterType = .parametric
            band.frequency = winampEQFrequencies[index]
            band.bandwidth = 0.5
            band.gain = 0
            band.bypass = false
        }

        engine.attach(playerNode)
        engine.attach(eq)
        engine.connect(playerNode, to: eq, format: nil)
        engine.connect(eq, to: mixer, format: nil)

        do {
            try engine.start()
        } catch {
            print("MacAmp: failed to start audio engine: \(error)")
        }
    }

    func setEQBand(_ index: Int, gain: Float) {
        guard eq.bands.indices.contains(index) else { return }
        let clamped = max(-12, min(12, gain))
        eq.bands[index].gain = clamped
        bandGains[index] = clamped
    }

    func applyPreset(_ preset: EQPreset) {
        preampDB = preset.preamp
        for (i, gain) in preset.bands.enumerated() {
            setEQBand(i, gain: gain)
        }
    }

    // MARK: Loading

    func load(_ track: Track) {
        stop()
        do {
            let file = try AVAudioFile(forReading: track.url)
            audioFile = file
            sampleRate = file.processingFormat.sampleRate
            duration = Double(file.length) / sampleRate
            nowPlayingTitle = track.title
            nowPlayingArtist = track.artist
            currentURL = track.url
            seekOffset = 0
            currentTime = 0
            channelCount = file.processingFormat.channelCount
            sampleRateKHz = Int((sampleRate / 1000).rounded())
            if duration > 0, let fileSize = try? FileManager.default.attributesOfItem(atPath: track.url.path)[.size] as? Int {
                bitrateKbps = Int((Double(fileSize) * 8 / duration) / 1000)
            } else {
                bitrateKbps = 0
            }
        } catch {
            print("MacAmp: failed to load \(track.url): \(error)")
            audioFile = nil
            duration = 0
        }
    }

    // MARK: Transport

    func play() {
        guard let file = audioFile else { return }
        if state == .paused {
            playerNode.play()
            startTimer()
            state = .playing
            return
        }
        scheduleFromCurrentOffset(file: file)
        playerNode.play()
        startTimer()
        state = .playing
    }

    func pause() {
        guard state == .playing else { return }
        playerNode.pause()
        stopTimer()
        state = .paused
    }

    func stop() {
        playerNode.stop()
        stopTimer()
        state = .stopped
        currentTime = 0
        seekOffset = 0
    }

    func togglePlayPause() {
        switch state {
        case .playing: pause()
        case .paused, .stopped: play()
        }
    }

    func seek(to time: TimeInterval) {
        guard let file = audioFile else { return }
        let wasPlaying = state == .playing
        playerNode.stop()
        seekOffset = max(0, min(time, duration))
        currentTime = seekOffset
        if wasPlaying {
            scheduleFromCurrentOffset(file: file)
            playerNode.play()
            state = .playing
        }
    }

    /// No-op for local playback; only meaningful for remote-controlled sources.
    func refresh() {}

    func next() { onTrackFinished?() }
    func previous() { onTrackFinished?() }

    // MARK: Scheduling helpers

    private func scheduleFromCurrentOffset(file: AVAudioFile) {
        let startFrame = AVAudioFramePosition(seekOffset * sampleRate)
        let frameCount = AVAudioFrameCount(file.length - startFrame)
        guard frameCount > 0 else {
            currentTime = duration
            handleFinished()
            return
        }
        playerNode.scheduleSegment(
            file,
            startingFrame: startFrame,
            frameCount: frameCount,
            at: nil
        ) { [weak self] in
            Task { @MainActor in
                self?.handleFinishedIfStillCurrent()
            }
        }
    }

    private func handleFinishedIfStillCurrent() {
        guard state == .playing else { return }
        handleFinished()
    }

    private func handleFinished() {
        stop()
        onTrackFinished?()
    }

    private func startTimer() {
        stopTimer()
        displayTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(displayTimer!, forMode: .common)
    }

    private func stopTimer() {
        displayTimer?.invalidate()
        displayTimer = nil
    }

    private func tick() {
        guard let nodeTime = playerNode.lastRenderTime,
              let playerTime = playerNode.playerTime(forNodeTime: nodeTime) else { return }
        let elapsed = Double(playerTime.sampleTime) / playerTime.sampleRate
        currentTime = min(seekOffset + elapsed, duration)
    }
}
