import Foundation
import Combine
import AppKit

/// Remote-controls the installed Spotify.app via Apple Events / AppleScript.
///
/// Important: Spotify's streams are DRM-protected, so this does NOT decode
/// or route audio through MacAmp — it drives the real Spotify app's
/// transport and mirrors its now-playing state into our UI. Audio is heard
/// via Spotify itself. Requires Spotify.app installed and macOS Automation
/// permission (the OS will prompt on first control attempt).
@MainActor
final class SpotifyController: ObservableObject, PlaybackSource {

    @Published private(set) var state: PlaybackState = .stopped
    var statePublisher: AnyPublisher<PlaybackState, Never> { $state.eraseToAnyPublisher() }

    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    var timePublisher: AnyPublisher<(TimeInterval, TimeInterval), Never> {
        Publishers.CombineLatest($currentTime, $duration).eraseToAnyPublisher()
    }

    @Published private(set) var nowPlayingTitle: String = ""
    @Published private(set) var nowPlayingArtist: String?
    var nowPlayingPublisher: AnyPublisher<(String, String?), Never> {
        Publishers.CombineLatest($nowPlayingTitle, $nowPlayingArtist).eraseToAnyPublisher()
    }

    @Published private(set) var artworkURL: String?
    @Published private(set) var isSpotifyRunning: Bool = false
    @Published private(set) var lastError: String?

    var volume: Float {
        get { Float(runNumber("sound volume of application \"Spotify\"") ?? 100) / 100 }
        set { run("set sound volume of application \"Spotify\" to \(Int(newValue * 100))") }
    }

    private nonisolated(unsafe) var pollTimer: Timer?

    init() {
        startPolling()
    }

    deinit {
        pollTimer?.invalidate()
    }

    func play() {
        run("tell application \"Spotify\" to play")
        refresh()
    }

    func pause() {
        run("tell application \"Spotify\" to pause")
        refresh()
    }

    func stop() {
        run("tell application \"Spotify\" to pause")
        refresh()
    }

    func togglePlayPause() {
        run("tell application \"Spotify\" to playpause")
        refresh()
    }

    func seek(to time: TimeInterval) {
        run("tell application \"Spotify\" to set player position to \(time)")
        refresh()
    }

    func next() {
        run("tell application \"Spotify\" to next track")
        refresh()
    }

    func previous() {
        run("tell application \"Spotify\" to previous track")
        refresh()
    }

    /// Polls Spotify's scripting interface for current state. Cheap enough
    /// to call on a timer since it's just local Apple Events, no network.
    func refresh() {
        guard isSpotifyInstalled() else {
            isSpotifyRunning = false
            return
        }
        isSpotifyRunning = NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == "com.spotify.client"
        }
        guard isSpotifyRunning else {
            state = .stopped
            return
        }

        let playerState = runString("tell application \"Spotify\" to player state as string") ?? "stopped"
        switch playerState {
        case "playing": state = .playing
        case "paused": state = .paused
        default: state = .stopped
        }

        if state != .stopped {
            nowPlayingTitle = runString("tell application \"Spotify\" to name of current track") ?? ""
            nowPlayingArtist = runString("tell application \"Spotify\" to artist of current track")
            artworkURL = runString("tell application \"Spotify\" to artwork url of current track")
            duration = (runNumber("tell application \"Spotify\" to duration of current track") ?? 0) / 1000
            currentTime = runNumber("tell application \"Spotify\" to player position") ?? 0
        }
    }

    private func startPolling() {
        refresh()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        RunLoop.main.add(pollTimer!, forMode: .common)
    }

    private func isSpotifyInstalled() -> Bool {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.spotify.client") != nil
    }

    // MARK: AppleScript plumbing

    @discardableResult
    private func run(_ script: String) -> NSAppleEventDescriptor? {
        guard let appleScript = NSAppleScript(source: script) else { return nil }
        var errorDict: NSDictionary?
        let result = appleScript.executeAndReturnError(&errorDict)
        if let errorDict {
            lastError = errorDict.description
        } else {
            lastError = nil
        }
        return result
    }

    private func runString(_ script: String) -> String? {
        run(script)?.stringValue
    }

    private func runNumber(_ script: String) -> Double? {
        guard let descriptor = run(script) else { return nil }
        let value = descriptor.doubleValue
        return value == 0 && descriptor.stringValue == nil ? nil : value
    }
}
