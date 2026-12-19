import Foundation

struct SongMemory: Identifiable, Codable {
    var id = UUID()
    var song = ""
    var story = ""
    var photo: Data?
}

struct UserAlbum: Identifiable, Codable {
    var id = UUID()
    var title = ""
    var cover: Data?
    var start = Date()
    var end = Date()
    var songs: [SongMemory] = []
    var take = ""
    var leave = ""
}

struct AlbumStore {
    var url = URL.applicationSupportDirectory.appending(path: "HiddenTrack/albums.json")

    func load() throws -> [UserAlbum] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        return try JSONDecoder().decode([UserAlbum].self, from: Data(contentsOf: url))
    }

    func save(_ albums: [UserAlbum]) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(albums).write(to: url, options: .atomic)
    }
}
