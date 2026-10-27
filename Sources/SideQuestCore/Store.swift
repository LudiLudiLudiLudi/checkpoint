import Foundation

/// Local JSON storage. Writes are atomic (temp file + rename), so a crash mid-save
/// leaves the previous file intact. A file that can't be decoded is moved aside, never deleted.
public struct Store {
    public enum LoadResult: Equatable {
        case fresh                       // no file yet
        case loaded
        case recovered(backup: URL)      // file was corrupt; moved to `backup`, started empty
        case unreadable(String)          // exists but can't be read (permissions etc.): caller must not overwrite it
    }

    public let url: URL

    public init(url: URL) { self.url = url }

    public static func defaultURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("SideQuest95", isDirectory: true)
            .appendingPathComponent("state.json")
    }

    public func load() -> (Board, LoadResult) {
        guard FileManager.default.fileExists(atPath: url.path) else { return (Board(), .fresh) }
        let data: Data
        do { data = try Data(contentsOf: url) } catch { return (Board(), .unreadable(error.localizedDescription)) }
        do {
            var board = try JSONDecoder().decode(Board.self, from: data)
            board.normalize()
            return (board, .loaded)
        } catch {
            let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
            let suffix = UUID().uuidString.prefix(6)
            let backup = url.deletingLastPathComponent().appendingPathComponent("state.corrupt-\(stamp)-\(suffix).json")
            do { try FileManager.default.moveItem(at: url, to: backup) } catch {
                return (Board(), .unreadable("couldn't move corrupt file aside: \(error.localizedDescription)"))
            }
            return (Board(), .recovered(backup: backup))
        }
    }

    public func save(_ board: Board) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        try enc.encode(board).write(to: url, options: .atomic)
    }
}
