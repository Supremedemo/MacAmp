import Foundation
import Combine

/// Single source of truth the UI binds to. Owns the local engine, the
/// Spotify remote-control bridge, and the playlist, and exposes one
/// unified transport regardless of which source is active.
@MainActor
final class PlayerCoordinator: ObservableObject {
    @Published var source: SourceKind = .local {
        didSet { sourceDidChange(from: oldValue) }
    }
    @Published var isPlaylistVisible: Bool = true
    @Published var isEQVisible: Bool = false

    let playlist = Playlist()
    let local = LocalAudioEngine()
    let spotify = SpotifyController()

    @Published private(set) var state: PlaybackState = .stopped
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var title: String = ""
    @Published private(set) var artist: String?
    @Published var volume: Float = 0.8 {
        didSet { active.volume = volume }
    }
    @Published var balance: Float = 0 {
        didSet { local.balance = balance }
    }

    private var cancellables = Set<AnyCancellable>()
    private var activeCancellables = Set<AnyCancellable>()

    private var active: PlaybackSource { source == .local ? local : spotify }

    init() {
        local.onTrackFinished = { [weak self] in self?.advance() }
        bindActive()

        playlist.$currentIndex
            .sink { [weak self] index in
                guard let self, self.source == .local, let index, self.playlist.tracks.indices.contains(index) else { return }
                self.local.load(self.playlist.tracks[index])
            }
            .store(in: &cancellables)
    }

    func selectSource(_ kind: SourceKind) {
        source = kind
    }

    private func sourceDidChange(from old: SourceKind) {
        if old == .local { local.pause() }
        if old == .spotify { /* leave Spotify's own playback alone */ }
        bindActive()
        if source == .local, let track = playlist.currentTrack {
            local.load(track)
        }
    }

    private func bindActive() {
        activeCancellables.removeAll()
        let source = active
        source.statePublisher.receive(on: DispatchQueue.main).sink { [weak self] in self?.state = $0 }.store(in: &activeCancellables)
        source.timePublisher.receive(on: DispatchQueue.main).sink { [weak self] time, dur in
            self?.currentTime = time
            self?.duration = dur
        }.store(in: &activeCancellables)
        source.nowPlayingPublisher.receive(on: DispatchQueue.main).sink { [weak self] title, artist in
            self?.title = title
            self?.artist = artist
        }.store(in: &activeCancellables)
    }

    // MARK: Transport (delegates to whichever source is active)

    func togglePlayPause() { active.togglePlayPause() }
    func stop() { active.stop() }
    func seek(to time: TimeInterval) { active.seek(to: time) }

    func advance() {
        if source == .spotify {
            spotify.next()
            return
        }
        if let track = playlist.advance() {
            local.load(track)
            local.play()
        } else {
            local.stop()
        }
    }

    func retreat() {
        if source == .spotify {
            spotify.previous()
            return
        }
        if let track = playlist.retreat() {
            local.load(track)
            local.play()
        } else {
            local.stop()
        }
    }

    func playTrack(at index: Int) {
        guard source == .local else { return }
        playlist.select(index: index)
        local.load(playlist.tracks[index])
        local.play()
    }
}
