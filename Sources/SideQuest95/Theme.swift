import SwiftUI
import SideQuestCore

/// SideQuest 95 look: muted teal + purple, beveled 90s chrome, plain readable body text.
enum Theme {
    static let teal = Color(red: 0.16, green: 0.47, blue: 0.47)
    static let purple = Color(red: 0.36, green: 0.29, blue: 0.53)
    static let face = Color(red: 0.86, green: 0.85, blue: 0.88)      // window gray with a lavender hint
    static let card = Color(red: 0.97, green: 0.97, blue: 0.98)
    static let ink = Color(red: 0.10, green: 0.10, blue: 0.14)
    static let muted = Color(red: 0.36, green: 0.36, blue: 0.42)
    static let light = Color.white
    static let shadow = Color(red: 0.42, green: 0.41, blue: 0.47)

    static let titleFont = Font.system(size: 11, weight: .heavy, design: .monospaced)
    static let chromeFont = Font.system(size: 10, weight: .semibold, design: .monospaced)
    static let questFont = Font.system(size: 13, weight: .semibold)
    static let bodyFont = Font.system(size: 12)
}

/// Classic raised / sunken bevel.
struct Bevel: ViewModifier {
    var sunken = false
    func body(content: Content) -> some View {
        content.overlay(
            GeometryReader { g in
                let w = g.size.width, h = g.size.height
                Path { p in p.move(to: .init(x: 0, y: h)); p.addLine(to: .zero); p.addLine(to: .init(x: w, y: 0)) }
                    .stroke(sunken ? Theme.shadow : Theme.light, lineWidth: 1)
                Path { p in p.move(to: .init(x: w, y: 0)); p.addLine(to: .init(x: w, y: h)); p.addLine(to: .init(x: 0, y: h)) }
                    .stroke(sunken ? Theme.light : Theme.shadow, lineWidth: 1)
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
