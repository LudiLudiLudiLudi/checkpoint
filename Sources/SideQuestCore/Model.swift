import Foundation

/// One main quest with a single current sub-goal.
public struct Quest: Codable, Equatable, Identifiable {
    public var id: UUID
    public var title: String
    public var subgoal: String

    public init(id: UUID = UUID(), title: String, subgoal: String = "") {
        self.id = id
        self.title = title
        self.subgoal = subgoal
    }
}

public enum ViewMode: String, Codable, CaseIterable {
    case compact, cards
}

/// Look of the panel. Raw values are what's saved, so don't rename them.
public enum ThemeID: String, Codable, CaseIterable {
    case minesweeper   // classic gray 95 window, LED counters, flag/mine/smiley (default)
    case rts           // late-90s strategy game: parchment, wood, gold resource bar
    case lan           // early-2000s LAN party HUD: dark olive, green-yellow readouts
    case y2k           // Y2K MP3 player skin: graphite, green LCD, tiny hardware buttons

    public var displayName: String {
        switch self {
        case .minesweeper: return "Minesweeper 95"
        case .rts: return "Strategy 98"
        case .lan: return "LAN Party HUD"
        case .y2k: return "Y2K MP3 Player"
        }
    }

    /// Looks saved by older builds (SideQuest 95) map onto the new set, so an upgrade never
    /// drops back to an error or loses the user's choice entirely.
    public static func migrating(_ raw: String) -> ThemeID? {
        if let t = ThemeID(rawValue: raw) { return t }
        switch raw {
        case "win95", "sidequest", "quiet": return .minesweeper
        default: return nil
        }
    }

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        guard let t = ThemeID.migrating(raw) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown theme \(raw)"))
        }
        self = t
    }
}

/// Saved panel position for one display, stored relative to that display's visible frame
/// so it survives resolution / dock changes.
public struct SavedPosition: Codable, Equatable {
    public var dx: Double   // panel minX - visibleFrame minX
    public var dyTop: Double // visibleFrame maxY - panel maxY (distance from top)

    public init(dx: Double, dyTop: Double) {
        self.dx = dx
        self.dyTop = dyTop
    }
}

public struct Settings: Codable, Equatable {
    public var alwaysOnTop = true
    public var positionLocked = false
    public var mode: ViewMode = .cards
    public var theme: ThemeID = .minesweeper
    /// Keyed by display ID (CGDirectDisplayID as string).
    public var positions: [String: SavedPosition] = [:]
    public var lastDisplay: String?

    public init() {}
}

/// Everything the app persists. Version field lets us migrate later.
public struct Board: Codable, Equatable {
    public static let maxQuests = 3
    public static let maxTitleLength = 80

    public var version = 1
    public var quests: [Quest] = []
    public var focusedID: UUID?
    public var completedCount = 0
    public var settings = Settings()

    public init() {}

    public var focused: Quest? { quests.first { $0.id == focusedID } }
    public var canAdd: Bool { quests.count < Board.maxQuests }

    public static func clean(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ")
        return String(t.prefix(maxTitleLength))
    }

    /// Light cleaning for live typing: keeps spaces where the user is typing, drops newlines, caps length.
    /// Full trimming happens on add and on load (normalize).
    public static func draft(_ s: String) -> String {
        String(s.replacingOccurrences(of: "\n", with: " ").prefix(maxTitleLength))
    }

    /// Adds a quest. Returns nil when full or the title is empty.
    @discardableResult
    public mutating func add(title: String, subgoal: String = "") -> Quest? {
        let t = Board.clean(title)
        guard canAdd, !t.isEmpty else { return nil }
        let q = Quest(title: t, subgoal: Board.clean(subgoal))
        quests.append(q)
        if focusedID == nil { focusedID = q.id }
        return q
    }

    /// Renames a quest. Empty titles are rejected (keeps the old title).
    public mutating func rename(_ id: UUID, to title: String) {
        guard !Board.clean(title).isEmpty, let i = index(id) else { return }
        quests[i].title = Board.draft(title)
    }

    public mutating func setSubgoal(_ id: UUID, _ text: String) {
        guard let i = index(id) else { return }
        quests[i].subgoal = Board.draft(text)
    }

    public mutating func focus(_ id: UUID) {
        if index(id) != nil { focusedID = id }
    }

    /// Moves a quest up (-1) or down (+1).
    public mutating func move(_ id: UUID, by delta: Int) {
        guard let i = index(id) else { return }
        let j = i + delta
        guard quests.indices.contains(j) else { return }
        quests.swapAt(i, j)
    }

    /// Drops a quest without counting it (abandoned, not finished).
    public mutating func remove(_ id: UUID) {
        guard let i = index(id) else { return }
        quests.remove(at: i)
        if focusedID == id { focusedID = quests.first?.id }
    }

    /// Finishes (removes) a quest and counts it. Focus moves to the first remaining quest.
    public mutating func finish(_ id: UUID) {
        guard let i = index(id) else { return }
        quests.remove(at: i)
        completedCount += 1
        if focusedID == id { focusedID = quests.first?.id }
    }

    /// Repairs anything a hand-edited or old file could break.
    public mutating func normalize() {
        var seen = Set<UUID>()
        quests = quests.filter { seen.insert($0.id).inserted }
        quests = quests.map { Quest(id: $0.id, title: Board.clean($0.title), subgoal: Board.clean($0.subgoal)) }
            .filter { !$0.title.isEmpty }
        if quests.count > Board.maxQuests { quests = Array(quests.prefix(Board.maxQuests)) }
        if focused == nil { focusedID = quests.first?.id }
        if completedCount < 0 { completedCount = 0 }
    }

    private func index(_ id: UUID) -> Int? { quests.firstIndex { $0.id == id } }
}

public enum TextDirection {
    /// True when the first strong character is Hebrew/Arabic. Used to align each line on its own.
    public static func isRTL(_ s: String) -> Bool {
        for scalar in s.unicodeScalars {
            switch scalar.value {
            case 0x0590...0x08FF, 0xFB1D...0xFDFF, 0xFE70...0xFEFF: return true
            case 0x41...0x5A, 0x61...0x7A, 0xC0...0x024F: return false
            default: continue
            }
        }
        return false
    }
}

public enum Quips {
    public static let finish = [
        "Quest complete! +100 XP",
        "Achievement unlocked: actually finished something",
        "Saved to floppy. Don't eject.",
        "It is now safe to turn off your computer. (Don't.)",
        "Level cleared. No cheat codes used.",
        "Rewind complete. Be kind.",
    ]
}

// Tolerant decoding: missing keys fall back to defaults, so older/partial files still load.
extension Settings {
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        alwaysOnTop = try c.decodeIfPresent(Bool.self, forKey: .alwaysOnTop) ?? alwaysOnTop
        positionLocked = try c.decodeIfPresent(Bool.self, forKey: .positionLocked) ?? positionLocked
        mode = (try? c.decodeIfPresent(ViewMode.self, forKey: .mode)) ?? mode
        theme = (try? c.decodeIfPresent(ThemeID.self, forKey: .theme)) ?? theme
        positions = (try? c.decodeIfPresent([String: SavedPosition].self, forKey: .positions)) ?? [:]
        lastDisplay = try c.decodeIfPresent(String.self, forKey: .lastDisplay)
    }
}

extension Board {
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        guard c.contains(.quests) || c.contains(.version) else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Not a Checkpoint save file"))
        }
        self.init()
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        quests = try c.decodeIfPresent([Quest].self, forKey: .quests) ?? []
        focusedID = try c.decodeIfPresent(UUID.self, forKey: .focusedID)
        completedCount = try c.decodeIfPresent(Int.self, forKey: .completedCount) ?? 0
        settings = (try? c.decodeIfPresent(Settings.self, forKey: .settings)) ?? Settings()
    }
}
