import Foundation
import Combine

enum PlaybackState: Equatable {
    case stopped
    case playing
    case paused
}

enum SourceKind: String, CaseIterable, Identifiable {
    case local = "Local"
    case spotify = "Spotify"
    var id: String { rawValue }
}

/// Common transport surface the main window binds to, regardless of whether
/// audio is actually being decoded locally (AVAudioEngine) or is playing
/// inside another app that we're remote-controlling (Spotify.app).
@MainActor
protocol PlaybackSource: AnyObject {
    var state: PlaybackState { get }
    var statePublisher: AnyPublisher<PlaybackState, Never> { get }

    var currentTime: TimeInterval { get }
    var duration: TimeInterval { get }
    var timePublisher: AnyPublisher<(TimeInterval, TimeInterval), Never> { get }

    var nowPlayingTitle: String { get }
    var nowPlayingArtist: String? { get }
    var nowPlayingPublisher: AnyPublisher<(String, String?), Never> { get }

    var volume: Float { get set }

    func play()
    func pause()
    func stop()
    func togglePlayPause()
    func seek(to time: TimeInterval)
    func next()
    func previous()

    /// Called periodically by the UI so remote-controlled sources (Spotify)
    /// can poll for state changes. Local engine no-ops.
    func refresh()
}
