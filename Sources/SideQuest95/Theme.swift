import SwiftUI
import SideQuestCore

/// How the bottom strip reads in each theme.
enum StatusStyle { case minesweeper, resources, hud, lcd }

/// One look of the panel. Views read the active one through `Theme`.
/// Each theme is its own small world (frame, title bar, icons, status strip), not a recolor.
struct Palette {
    var accent: Color        // focus marker, ▶
    var accent2: Color       // ↳ sub-goal arrow
    var face: Color          // window body
    var card: Color          // fields and the focused card
    var ink: Color
    var muted: Color
    var light: Color         // bevel highlight
    var shadow: Color        // bevel shadow (or the 1px outline when bevels are off)
    var dark: Color?         // outer bevel line (Windows 95 has a black one)
    var titleBar: [Color]    // one color = solid, two = gradient
    var titleText: Color
    var titleFont: Font
    var chromeFont: Font
    var questFont: Font
    var bodyFont: Font
    var title = "Checkpoint"
    var logo: PixelArt
    var focusMark: PixelArt
    var idleMark: PixelArt
    var status: StatusStyle
    var lcdBack = Color.black
    var lcdText = Color(red: 1, green: 0.1, blue: 0.1)
    var bevels = true

    /// Classic Windows 95 Minesweeper: #C0C0C0 face, 2px white/gray/black bevels, navy title bar,
    /// red LED counters around a smiley, flag on the quest you're on, unrevealed tiles for the rest.
    static let minesweeper = Palette(
        accent: Color(red: 0, green: 0, blue: 0.5),
        accent2: Color(red: 0, green: 0.5, blue: 0),
        face: Color(red: 0.753, green: 0.753, blue: 0.753),
        card: .white,
        ink: .black,
        muted: Color(red: 0.30, green: 0.30, blue: 0.30),
        light: .white,
        shadow: Color(red: 0.502, green: 0.502, blue: 0.502),
        dark: .black,
        titleBar: [Color(red: 0, green: 0, blue: 0.5)],
        titleText: .white,
        titleFont: .system(size: 11, weight: .bold),
        chromeFont: .system(size: 10, weight: .bold),
        questFont: .system(size: 13, weight: .semibold),
        bodyFont: .system(size: 12),
        logo: .mine, focusMark: .flag, idleMark: .tile,
        status: .minesweeper)

    /// Late-90s real-time strategy: parchment body, carved wood frame and title bar, gold lettering,
    /// a resource bar (gold = XP, villagers = open quests) and a banner on the quest you're on.
    static let rts = Palette(
        accent: Color(red: 0.48, green: 0.12, blue: 0.12),
        accent2: Color(red: 0.18, green: 0.36, blue: 0.18),
        face: Color(red: 0.85, green: 0.77, blue: 0.60),
        card: Color(red: 0.95, green: 0.90, blue: 0.78),
        ink: Color(red: 0.17, green: 0.11, blue: 0.05),
        muted: Color(red: 0.40, green: 0.30, blue: 0.19),
        light: Color(red: 0.97, green: 0.90, blue: 0.70),
        shadow: Color(red: 0.42, green: 0.27, blue: 0.14),
        dark: Color(red: 0.23, green: 0.14, blue: 0.07),
        titleBar: [Color(red: 0.33, green: 0.21, blue: 0.11), Color(red: 0.52, green: 0.34, blue: 0.17)],
        titleText: Color(red: 0.98, green: 0.84, blue: 0.45),
        titleFont: .system(size: 12, weight: .bold, design: .serif),
        chromeFont: .system(size: 10, weight: .bold, design: .serif),
        questFont: .system(size: 13, weight: .semibold),
        bodyFont: .system(size: 12),
        logo: .tower, focusMark: .banner, idleMark: .stone,
        status: .resources)

    /// Early-2000s LAN party HUD: dark olive glass, green-yellow readouts, thin lines, no bevels,
    /// a radar logo, a chevron on the active objective. No weapons, nothing moves.
    static let lan = Palette(
        accent: Color(red: 0.80, green: 0.90, blue: 0.45),
        accent2: Color(red: 0.90, green: 0.65, blue: 0.25),
        face: Color(red: 0.12, green: 0.14, blue: 0.10),
        card: Color(red: 0.17, green: 0.20, blue: 0.14),
        ink: Color(red: 0.87, green: 0.92, blue: 0.74),
        muted: Color(red: 0.60, green: 0.66, blue: 0.49),
        light: Color(red: 0.24, green: 0.28, blue: 0.19),
        shadow: Color(red: 0.38, green: 0.45, blue: 0.27),
        dark: nil,
        titleBar: [Color(red: 0.07, green: 0.09, blue: 0.06)],
        titleText: Color(red: 0.80, green: 0.90, blue: 0.45),
        titleFont: .system(size: 11, weight: .heavy, design: .monospaced),
        chromeFont: .system(size: 10, weight: .bold, design: .monospaced),
        questFont: .system(size: 13, weight: .semibold),
        bodyFont: .system(size: 12),
        title: "CHECKPOINT",
        logo: .radar, focusMark: .chevron, idleMark: .dot,
        status: .hud,
        bevels: false)

    /// Y2K MP3 player skin: brushed-silver body, graphite title strip with green LCD lettering,
    /// tiny hardware buttons, an LCD track display (track = quest) with a still equalizer.
    static let y2k = Palette(
        accent: Color(red: 0.16, green: 0.45, blue: 0.16),
        accent2: Color(red: 0.20, green: 0.33, blue: 0.55),
        face: Color(red: 0.77, green: 0.79, blue: 0.81),
        card: Color(red: 0.88, green: 0.90, blue: 0.91),
        ink: Color(red: 0.08, green: 0.09, blue: 0.11),
        muted: Color(red: 0.30, green: 0.32, blue: 0.36),
        light: Color(red: 0.96, green: 0.97, blue: 0.98),
        shadow: Color(red: 0.42, green: 0.44, blue: 0.48),
        dark: Color(red: 0.14, green: 0.15, blue: 0.17),
        titleBar: [Color(red: 0.17, green: 0.19, blue: 0.21), Color(red: 0.31, green: 0.33, blue: 0.36)],
        titleText: Color(red: 0.62, green: 0.94, blue: 0.48),
        titleFont: .system(size: 11, weight: .heavy, design: .monospaced),
        chromeFont: .system(size: 10, weight: .bold, design: .monospaced),
        questFont: .system(size: 13, weight: .semibold),
        bodyFont: .system(size: 12),
        title: "CHECKPOINT",
        logo: .equalizer, focusMark: .play, idleMark: .stopSquare,
        status: .lcd,
        lcdBack: Color(red: 0.08, green: 0.12, blue: 0.07),
        lcdText: Color(red: 0.55, green: 0.94, blue: 0.42))

    static func of(_ id: ThemeID) -> Palette {
        switch id {
        case .minesweeper: return .minesweeper
        case .rts: return .rts
        case .lan: return .lan
        case .y2k: return .y2k
        }
    }
}

/// The active look. AppModel sets `palette` whenever the saved theme changes; every view observes
/// the model, so a theme switch redraws everything without touching quests, focus or position.
enum Theme {
    nonisolated(unsafe) static var palette = Palette.minesweeper
    /// Which theme `palette` is. Styles and modifiers store it so SwiftUI sees them change on a
    /// theme switch; otherwise it keeps reusing their cached body in the old colors.
    nonisolated(unsafe) static var current = ThemeID.minesweeper {
        didSet { palette = .of(current) }
    }

    static var teal: Color { palette.accent }
    static var purple: Color { palette.accent2 }
    static var face: Color { palette.face }
    static var card: Color { palette.card }
    static var ink: Color { palette.ink }
    static var muted: Color { palette.muted }
    static var light: Color { palette.light }
    static var shadow: Color { palette.shadow }
    static var titleFont: Font { palette.titleFont }
    static var chromeFont: Font { palette.chromeFont }
    static var questFont: Font { palette.questFont }
    static var bodyFont: Font { palette.bodyFont }

    static var titleBar: some View {
        let c = palette.titleBar
        return LinearGradient(colors: c.count > 1 ? c : [c[0], c[0]], startPoint: .leading, endPoint: .trailing)
    }
}

// MARK: - Pixel icons

/// Tiny bitmap icon drawn from a character grid. All artwork here is original and drawn in code,
/// no copied game assets. `.` is transparent.
struct PixelArt {
    let rows: [String]
    let colors: [Character: Color]

    var width: Int { rows.map(\.count).max() ?? 0 }
    var height: Int { rows.count }

    private static let k = Color.black, w = Color.white
    private static let red = Color(red: 0.9, green: 0, blue: 0)
    private static let gold = Color(red: 0.98, green: 0.80, blue: 0.20), goldDark = Color(red: 0.62, green: 0.42, blue: 0.08)
    private static let hud = Color(red: 0.80, green: 0.90, blue: 0.45)
    private static let lcd = Color(red: 0.55, green: 0.94, blue: 0.42)
    private static let gray = Color(red: 0.753, green: 0.753, blue: 0.753), gray2 = Color(red: 0.502, green: 0.502, blue: 0.502)

    static let mine = PixelArt(rows: [
        "....k....",
        ".k.kkk.k.",
        "..kkkkk..",
        ".kkwwkkk.",
        "kkkwkkkkk",
        ".kkkkkkk.",
        "..kkkkk..",
        ".k.kkk.k.",
        "....k....",
    ], colors: ["k": k, "w": w])

    static let flag = PixelArt(rows: [
        "....rk...",
        "..rrrk...",
        "rrrrrk...",
        "..rrrk...",
        "....rk...",
        ".....k...",
        ".....k...",
        "...kkkkk.",
        ".kkkkkkkk",
    ], colors: ["r": red, "k": k])

    /// Unrevealed Minesweeper square: raised gray tile.
    static let tile = PixelArt(rows: [
        "wwwwwwwww",
        "wwwwwwwwd",
        "wwgggggdd",
        "wwgggggdd",
        "wwgggggdd",
        "wwgggggdd",
        "wwgggggdd",
        "wdddddddd",
        "ddddddddd",
    ], colors: ["w": w, "g": gray, "d": gray2])

    static let smiley = PixelArt(rows: [
        "...kkkkk...",
        "..kyyyyyk..",
        ".kyyyyyyyk.",
        "kyykyyykyyk",
        "kyyyyyyyyyk",
        "kyyyyyyyyyk",
        "kykyyyyykyk",
        "kyykkkkkyyk",
        ".kyyyyyyyk.",
        "..kyyyyyk..",
        "...kkkkk...",
    ], colors: ["k": k, "y": Color(red: 1, green: 1, blue: 0)])

    /// Same face, sunglasses on: shown for a moment after finishing a quest.
    static let cool = PixelArt(rows: [
        "...kkkkk...",
        "..kyyyyyk..",
        ".kyyyyyyyk.",
        "kkkkkkkkkkk",
        "kykkkykkkyk",
        "kyykyyykyyk",
        "kykyyyyykyk",
        "kyykkkkkyyk",
        ".kyyyyyyyk.",
        "..kyyyyyk..",
        "...kkkkk...",
    ], colors: ["k": k, "y": Color(red: 1, green: 1, blue: 0)])

    static let tower = PixelArt(rows: [
        "d.d.d.d.d",
        "ddddddddd",
        ".dgggggd.",
        ".dgdgdgd.",
        ".dgggggd.",
        ".dggbggd.",
        ".dgbbbgd.",
        ".dgbbbgd.",
        "ddddddddd",
    ], colors: ["d": Color(red: 0.25, green: 0.22, blue: 0.20), "g": Color(red: 0.72, green: 0.70, blue: 0.66),
                "b": Color(red: 0.42, green: 0.25, blue: 0.10)])

    static let banner = PixelArt(rows: [
        "y........",
        "prrrrr...",
        "prryrrr..",
        "pryyyrrr.",
        "prryrrr..",
        "prrrrr...",
        "p........",
        "p........",
        "pp.......",
    ], colors: ["y": gold, "p": Color(red: 0.36, green: 0.22, blue: 0.10), "r": Color(red: 0.62, green: 0.10, blue: 0.10)])

    static let stone = PixelArt(rows: [
        ".........",
        "...ddd...",
        "..dgggd..",
        ".dggggwd.",
        ".dgggggd.",
        ".dgggggd.",
        "..dgggd..",
        "...ddd...",
        ".........",
    ], colors: ["d": Color(red: 0.42, green: 0.27, blue: 0.14), "g": Color(red: 0.70, green: 0.60, blue: 0.42), "w": Color(red: 0.95, green: 0.90, blue: 0.78)])

    static let coin = PixelArt(rows: [
        "..ooo..",
        ".oyyyo.",
        "oyyYyyo",
        "oyYYYyo",
        "oyyYyyo",
        ".oyyyo.",
        "..ooo..",
    ], colors: ["o": goldDark, "y": gold, "Y": Color(red: 1, green: 0.95, blue: 0.65)])

    static let villager = PixelArt(rows: [
        "..sss..",
        "..sss..",
        "...s...",
        ".ccccc.",
        "c.ccc.c",
        "..c.c..",
        "..c.c..",
    ], colors: ["s": Color(red: 0.93, green: 0.74, blue: 0.56), "c": Color(red: 0.20, green: 0.32, blue: 0.62)])

    static let radar = PixelArt(rows: [
        "..ggggg..",
        ".g.....g.",
        "g.......g",
        "g.....G.g",
        "g...g...g",
        "g....g..g",
        "g.....g.g",
        ".g.....g.",
        "..ggggg..",
    ], colors: ["g": hud, "G": Color(red: 1, green: 0.75, blue: 0.3)])

    static let chevron = PixelArt(rows: [
        "g......",
        "gg.....",
        ".gg....",
        "..gg...",
        ".gg....",
        "gg.....",
        "g......",
    ], colors: ["g": hud])

    static let dot = PixelArt(rows: [
        ".......",
        ".......",
        "..ggg..",
        "..ggg..",
        "..ggg..",
        ".......",
        ".......",
    ], colors: ["g": Color(red: 0.38, green: 0.45, blue: 0.27)])

    static let medkit = PixelArt(rows: [
        "..ggg..",
        "..ggg..",
        "ggggggg",
        "ggggggg",
        "ggggggg",
        "..ggg..",
        "..ggg..",
    ], colors: ["g": hud])

    static let equalizer = PixelArt(rows: [
        ".......g.",
        ".g.....g.",
        ".g...g.g.",
        ".g.g.g.g.",
        "gg.g.g.gg",
        "gg.g.g.gg",
        "ggggggggg",
    ], colors: ["g": lcd])

    static let play = PixelArt(rows: [
        "g......",
        "ggg....",
        "ggggg..",
        "ggggggg",
        "ggggg..",
        "ggg....",
        "g......",
    ], colors: ["g": Color(red: 0.16, green: 0.45, blue: 0.16)])

    static let stopSquare = PixelArt(rows: [
        ".......",
        ".ggggg.",
        ".ggggg.",
        ".ggggg.",
        ".ggggg.",
        ".ggggg.",
        ".......",
    ], colors: ["g": Color(red: 0.55, green: 0.57, blue: 0.60)])
}

struct PixelIcon: View {
    let art: PixelArt
    var scale: CGFloat = 1.5

    var body: some View {
        Canvas { ctx, _ in
            for (y, row) in art.rows.enumerated() {
                for (x, ch) in row.enumerated() {
                    guard let c = art.colors[ch] else { continue }
                    ctx.fill(Path(CGRect(x: CGFloat(x) * scale, y: CGFloat(y) * scale, width: scale, height: scale)), with: .color(c))
                }
            }
        }
        .frame(width: CGFloat(art.width) * scale, height: CGFloat(art.height) * scale)
        .accessibilityHidden(true)
    }
}

/// Classic raised / sunken bevel. Windows 95 adds the black outer line on the shadow side.
struct Bevel: ViewModifier {
    var sunken = false
    var theme = Theme.current
    func body(content: Content) -> some View {
        let p = Theme.palette
        content.overlay(
            GeometryReader { g in
                let w = g.size.width, h = g.size.height
                if p.bevels {
                    let hi = sunken ? (p.dark ?? p.shadow) : p.light
                    let lo = sunken ? p.light : (p.dark ?? p.shadow)
                    Path { q in q.move(to: .init(x: 0, y: h)); q.addLine(to: .zero); q.addLine(to: .init(x: w, y: 0)) }
                        .stroke(hi, lineWidth: 1)
                    Path { q in q.move(to: .init(x: w, y: 0)); q.addLine(to: .init(x: w, y: h)); q.addLine(to: .init(x: 0, y: h)) }
                        .stroke(lo, lineWidth: 1)
                    if p.dark != nil {   // inner line: the second pixel of a 95 bevel
                        Path { q in q.move(to: .init(x: 1, y: h - 1)); q.addLine(to: .init(x: 1, y: 1)); q.addLine(to: .init(x: w - 1, y: 1)) }
                            .stroke(sunken ? p.shadow : p.face, lineWidth: 1)
                        Path { q in q.move(to: .init(x: w - 1, y: 1)); q.addLine(to: .init(x: w - 1, y: h - 1)); q.addLine(to: .init(x: 1, y: h - 1)) }
                            .stroke(sunken ? p.face : p.shadow, lineWidth: 1)
                    }
                } else {
                    Rectangle().stroke(p.shadow, lineWidth: 1)
                }
            }
        )
    }
}

extension View {
    func bevel(sunken: Bool = false) -> some View { modifier(Bevel(sunken: sunken)) }

    /// Aligns a line by its own text direction, so Hebrew lines sit right and English left.
    func direction(for text: String) -> some View {
        environment(\.layoutDirection, TextDirection.isRTL(text) ? .rightToLeft : .leftToRight)
    }
}

/// Small square 95-style button.
struct ChromeButtonStyle: ButtonStyle {
    var active = false
    var theme = Theme.current
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.chromeFont)
            .foregroundStyle(Theme.ink)
            .frame(minWidth: 16, minHeight: 14)
            .padding(.horizontal, 2)
            .background(active ? Theme.card : Theme.face)
            .bevel(sunken: configuration.isPressed || active)
            .contentShape(Rectangle())
    }
}

/// Minesweeper-style counter: red seven-segment-ish digits on black. Drawn with a monospaced
/// font, no bitmap assets.
struct LEDCounter: View {
    let value: Int
    var theme = Theme.current
    var body: some View {
        Text(String(format: "%03d", min(max(value, 0), 999)))
            .font(.system(size: 13, weight: .black, design: .monospaced))
            .foregroundStyle(Theme.palette.lcdText)
            .padding(.horizontal, 3)
            .background(Theme.palette.lcdBack)
            .bevel(sunken: true)
            .accessibilityLabel("\(value)")
    }
}
