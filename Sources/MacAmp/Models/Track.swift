import Foundation

struct Track: Identifiable, Codable, Equatable {
    let id: UUID
    var url: URL
    var title: String
    var artist: String?
    var duration: TimeInterval?

    init(id: UUID = UUID(), url: URL, title: String, artist: String? = nil, duration: TimeInterval? = nil) {
        self.id = id
        self.url = url
        self.title = title
        self.artist = artist
        self.duration = duration
    }

    var displayTitle: String {
        if let artist, !artist.isEmpty {
            return "\(artist) - \(title)"
        }
        return title
    }
}
