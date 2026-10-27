import SwiftUI
import SideQuestCore

/// One look of the panel. Views read the active one through `Theme`.
struct Palette {
    var accent: Color        // focus marker, ▶
    var accent2: Color       // ↳ sub-goal arrow
    var face: Color          // window body
    var card: Color          // fields and the focused card
    var ink: Color
    var muted: Color
    var light: Color         // bevel highlight
    var shadow: Color        // bevel shadow
    var dark: Color?         // outer bevel line (Windows 95 has a black one)
    var titleBar: [Color]    // one color = solid, two = gradient
    var titleText: Color
    var titleFont: Font
    var chromeFont: Font
    var questFont: Font
    var bodyFont: Font
    var ledCounter = false   // Minesweeper-style red digits in the status strip
    var bevels = true

    static let sidequest = Palette(
        accent: Color(red: 0.16, green: 0.47, blue: 0.47),
        accent2: Color(red: 0.36, green: 0.29, blue: 0.53),
        face: Color(red: 0.86, green: 0.85, blue: 0.88),      // window gray with a lavender hint
        card: Color(red: 0.97, green: 0.97, blue: 0.98),
        ink: Color(red: 0.10, green: 0.10, blue: 0.14),
        muted: Color(red: 0.36, green: 0.36, blue: 0.42),
        light: .white,
        shadow: Color(red: 0.42, green: 0.41, blue: 0.47),
        dark: nil,
        titleBar: [Color(red: 0.36, green: 0.29, blue: 0.53), Color(red: 0.16, green: 0.47, blue: 0.47)],
        titleText: .white,
        titleFont: .system(size: 11, weight: .heavy, design: .monospaced),
        chromeFont: .system(size: 10, weight: .semibold, design: .monospaced),
        questFont: .system(size: 13, weight: .semibold),
        bodyFont: .system(size: 12))

    /// Classic Windows 95: #C0C0C0 face, 2px white/gray/black bevels, navy title bar,
    /// and a Minesweeper-style LED counter for XP. Drawn from scratch, no copied assets.
    static let win95 = Palette(
        accent: Color(red: 0, green: 0, blue: 0.5),
        accent2: Color(red: 0.5, green: 0, blue: 0),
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
        ledCounter: true)

    static let quiet = Palette(
        accent: Color(red: 0.25, green: 0.38, blue: 0.55),
        accent2: Color(red: 0.45, green: 0.47, blue: 0.52),
        face: Color(red: 0.965, green: 0.965, blue: 0.96),
        card: .white,
        ink: Color(red: 0.13, green: 0.14, blue: 0.16),
        muted: Color(red: 0.40, green: 0.42, blue: 0.46),
        light: Color(red: 0.965, green: 0.965, blue: 0.96),
        shadow: Color(red: 0.85, green: 0.85, blue: 0.86),
        dark: nil,
        titleBar: [Color(red: 0.90, green: 0.90, blue: 0.91)],
        titleText: Color(red: 0.13, green: 0.14, blue: 0.16),
        titleFont: .system(size: 11, weight: .semibold),
        chromeFont: .system(size: 10, weight: .medium),
        questFont: .system(size: 13, weight: .medium),
        bodyFont: .system(size: 12),
        bevels: false)

    static func of(_ id: ThemeID) -> Palette {
        switch id {
        case .sidequest: return .sidequest
        case .win95: return .win95
        case .quiet: return .quiet
        }
    }
}

/// The active look. AppModel sets `palette` whenever the saved theme changes; every view observes
/// the model, so a theme switch redraws everything without touching quests, focus or position.
enum Theme {
    nonisolated(unsafe) static var palette = Palette.sidequest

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

/// Classic raised / sunken bevel. Windows 95 adds the black outer line on the shadow side.
struct Bevel: ViewModifier {
    var sunken = false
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
    var body: some View {
        Text(String(format: "%03d", min(max(value, 0), 999)))
            .font(.system(size: 13, weight: .black, design: .monospaced))
            .foregroundStyle(Color(red: 1, green: 0.1, blue: 0.1))
            .padding(.horizontal, 3)
            .background(Color.black)
            .bevel(sunken: true)
            .accessibilityLabel("\(value)")
    }
}
