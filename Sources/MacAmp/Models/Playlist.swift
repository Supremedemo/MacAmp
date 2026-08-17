import Foundation
import AVFoundation

enum RepeatMode: String, Codable {
    case off, all, one
}

@MainActor
final class Playlist: ObservableObject {
    @Published var tracks: [Track] = []
    @Published var currentIndex: Int?
    @Published var shuffle: Bool = false
    @Published var repeatMode: RepeatMode = .off

    private var shuffleOrder: [Int] = []
    private var shufflePosition: Int = 0

    private static var storeURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MacAmp", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("playlist.json")
    }

    init() {
        load()
    }

    var currentTrack: Track? {
        guard let currentIndex, tracks.indices.contains(currentIndex) else { return nil }
        return tracks[currentIndex]
    }

    static let supportedExtensions: Set<String> = ["mp3", "m4a", "wav", "aiff", "aif", "flac", "aac"]

    func addFiles(_ urls: [URL]) {
        let newTracks = urls
            .filter { Self.supportedExtensions.contains($0.pathExtension.lowercased()) }
            .map { url in Track(url: url, title: url.deletingPathExtension().lastPathComponent) }
        tracks.append(contentsOf: newTracks)
        if currentIndex == nil, !tracks.isEmpty {
            currentIndex = 0
        }
        rebuildShuffleOrder()
        save()
        Task { await loadDurations(for: newTracks) }
    }

    private func loadDurations(for newTracks: [Track]) async {
        for track in newTracks {
            let asset = AVURLAsset(url: track.url)
            guard let cmDuration = try? await asset.load(.duration) else { continue }
            let seconds = CMTimeGetSeconds(cmDuration)
            guard seconds.isFinite, let idx = tracks.firstIndex(where: { $0.id == track.id }) else { continue }
            tracks[idx].duration = seconds
        }
    }

    func remove(at offsets: IndexSet) {
        tracks.remove(atOffsets: offsets)
        if let currentIndex, !tracks.indices.contains(currentIndex) {
            self.currentIndex = tracks.isEmpty ? nil : max(0, tracks.count - 1)
        }
        rebuildShuffleOrder()
        save()
    }

    func clear() {
        tracks.removeAll()
        currentIndex = nil
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        tracks.move(fromOffsets: source, toOffset: destination)
        rebuildShuffleOrder()
        save()
    }

    func select(index: Int) {
        guard tracks.indices.contains(index) else { return }
        currentIndex = index
    }

    func advance() -> Track? {
        guard !tracks.isEmpty, let currentIndex else { return tracks.first }
        if repeatMode == .one {
            return tracks[currentIndex]
        }
        if shuffle {
            shufflePosition += 1
            if shufflePosition >= shuffleOrder.count {
                if repeatMode == .all {
                    rebuildShuffleOrder()
                    shufflePosition = 0
                } else {
                    return nil
                }
            }
            self.currentIndex = shuffleOrder[shufflePosition]
            return self.currentTrack
        }
        let next = currentIndex + 1
        if next < tracks.count {
            self.currentIndex = next
            return self.currentTrack
        } else if repeatMode == .all {
            self.currentIndex = 0
            return self.currentTrack
        }
        return nil
    }

    func retreat() -> Track? {
        guard !tracks.isEmpty, let currentIndex else { return tracks.last }
        if shuffle {
            shufflePosition = max(0, shufflePosition - 1)
            self.currentIndex = shuffleOrder[shufflePosition]
            return self.currentTrack
        }
        let prev = currentIndex - 1
        if prev >= 0 {
            self.currentIndex = prev
            return self.currentTrack
        } else if repeatMode == .all {
            self.currentIndex = tracks.count - 1
            return self.currentTrack
        }
        return nil
    }

    private func rebuildShuffleOrder() {
        shuffleOrder = Array(tracks.indices).shuffled()
        shufflePosition = 0
    }

    // MARK: Persistence

    private func save() {
        let urls = tracks.map { $0.url.absoluteString }
        try? (try? JSONEncoder().encode(urls))?.write(to: Self.storeURL)
    }

    private func load() {
        guard let data = try? Data(contentsOf: Self.storeURL),
              let urlStrings = try? JSONDecoder().decode([String].self, from: data) else { return }
        let urls = urlStrings.compactMap { URL(string: $0) }.filter { FileManager.default.fileExists(atPath: $0.path) }
        addFiles(urls)
    }
}
