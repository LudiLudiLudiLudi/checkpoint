import SwiftUI

// The twenty 0.3.0 themes. Each one starts from a written reference (ThemeID.reference) and
// changes the frame, title bar, buttons, focus style, icons and status/XP strip, not just colors.
// Names and artwork are original; nothing is copied from the products they recall.

private func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color { Color(red: r, green: g, blue: b) }

extension Palette {
    private static func base(face: Color, card: Color, ink: Color, muted: Color, accent: Color, accent2: Color,
                             light: Color, shadow: Color, dark: Color?, titleBar: [Color], titleText: Color,
                             title: String = "CHECKPOINT", logo: PixelArt = .empty, focusMark: PixelArt, idleMark: PixelArt,
                             status: StatusStyle, mono: Bool = false) -> Palette {
        let design: Font.Design = mono ? .monospaced : .default
        return Palette(accent: accent, accent2: accent2, face: face, card: card, ink: ink, muted: muted,
                       light: light, shadow: shadow, dark: dark, titleBar: titleBar, titleText: titleText,
                       titleFont: .system(size: 12, weight: .bold, design: design),
                       chromeFont: .system(size: 10, weight: .bold, design: mono ? .monospaced : .default),
                       // Quest text stays proportional: monospaced fallback spreads Hebrew letters apart.
                       questFont: .system(size: 13, weight: .semibold),
                       bodyFont: .system(size: 12),
                       title: title, logo: logo, focusMark: focusMark, idleMark: idleMark, status: status)
    }

    // MARK: Desktop

    /// 3.1 Program Manager: white client area in a gray sizing frame, navy centered title with the
    /// control-menu box, navy listbox selection, arrow cursor on the quest you're on.
    static let win31: Palette = {
        var p = base(face: .white, card: .white, ink: .black, muted: rgb(0.35, 0.35, 0.35),
                     accent: rgb(0, 0, 0.5), accent2: rgb(0, 0, 0.5), light: .white, shadow: rgb(0.5, 0.5, 0.5), dark: .black,
                     titleBar: [rgb(0, 0, 0.5)], titleText: .white, title: "Checkpoint",
                     focusMark: .cursorArrow, idleMark: .document, status: .segmentBar)
        p.titleLayout = .centered
        p.decor = .controlMenu
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = rgb(0, 0, 0.5); p.selectionInk = .white
        p.buttonFace = rgb(0.75, 0.75, 0.75); p.activeFace = rgb(0.6, 0.6, 0.6)
        p.outer = rgb(0.75, 0.75, 0.75); p.outerWidth = 4
        return p
    }()

    /// Mac OS 8 Platinum: light gray, pinstriped title with the name centered, close box,
    /// radio-button marks, lavender list selection, striped progress bar.
    static let platinum: Palette = {
        var p = base(face: rgb(0.87, 0.87, 0.87), card: .white, ink: .black, muted: rgb(0.36, 0.36, 0.36),
                     accent: rgb(0.27, 0.27, 0.75), accent2: rgb(0.27, 0.27, 0.75), light: .white, shadow: rgb(0.55, 0.55, 0.55), dark: nil,
                     titleBar: [rgb(0.87, 0.87, 0.87)], titleText: .black, title: "Checkpoint",
                     focusMark: .radioOn, idleMark: .radioOff, status: .platinumBar)
        p.titleLayout = .pinstripes
        p.pattern = rgb(0.6, 0.6, 0.6)
        p.decor = .closeBox
        p.focus = .invert
        p.selection = rgb(0.8, 0.8, 1); p.selectionInk = .black
        p.buttons = .rounded
        p.buttonFace = rgb(0.94, 0.94, 0.94); p.activeFace = rgb(0.72, 0.72, 0.95); p.activeInk = .black
        p.dark = nil
        return p
    }()

    /// 8-bit home computer: dark blue screen in a thick light blue border, blocky uppercase,
    /// reverse-video row for the current quest, READY. prompt in the strip.
    static let c64: Palette = {
        let screen = rgb(0.21, 0.16, 0.47), text = rgb(0.74, 0.70, 1.0)
        var p = base(face: screen, card: rgb(0.27, 0.22, 0.56), ink: text, muted: rgb(0.6, 0.56, 0.92),
                     accent: text, accent2: text, light: text, shadow: rgb(0.49, 0.44, 0.85), dark: nil,
                     titleBar: [screen], titleText: text, title: "CHECKPOINT 64",
                     focusMark: .solid(screen, w: 6, h: 9), idleMark: .dotMark(rgb(0.6, 0.56, 0.92)), status: .basic, mono: true)
        p.pixelTitle = true
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = text; p.selectionInk = screen
        p.buttons = .flat
        p.buttonFace = rgb(0.40, 0.35, 0.78); p.buttonInk = .white
        p.activeFace = text; p.activeInk = screen
        p.outer = rgb(0.49, 0.44, 0.85); p.outerWidth = 10
        return p
    }()

    /// Blue two-pane file manager: #0000AA, double-line cyan boxes, path chip in the top line,
    /// cyan selection bar, yellow [bracket] buttons, numbered function-key strip.
    static let dos: Palette = {
        let blue = rgb(0, 0, 0.67), cyan = rgb(0, 0.67, 0.67)
        var p = base(face: blue, card: rgb(0, 0, 0.5), ink: rgb(0.33, 1, 1), muted: rgb(0.75, 0.75, 0.75),
                     accent: rgb(1, 1, 0.33), accent2: rgb(1, 1, 0.33), light: rgb(0.33, 1, 1), shadow: rgb(0.33, 1, 1), dark: nil,
                     titleBar: [blue], titleText: .black, title: "C:\\QUESTS",
                     focusMark: .tri(.black), idleMark: .dotMark(rgb(0.33, 0.8, 0.8)), status: .fkeys, mono: true)
        p.titleLayout = .centered
        p.titleChip = cyan
        p.frame = .double(0)
        p.focus = .invert
        p.selection = cyan; p.selectionInk = .black
        p.buttons = .bracket
        p.buttonInk = rgb(1, 1, 0.33); p.activeFace = cyan; p.activeInk = .black
        return p
    }()

    // MARK: Consoles & arcade

    /// Four-green handheld: gray bezel, dark green title, LCD dot grid, rounded RPG boxes,
    /// a menu arrow on the current quest, HP bar.
    static let handheld: Palette = {
        let g0 = rgb(0.06, 0.22, 0.06), g1 = rgb(0.19, 0.38, 0.19), g2 = rgb(0.55, 0.67, 0.06), g3 = rgb(0.61, 0.74, 0.06)
        var p = base(face: g3, card: g3.opacity(0.6), ink: g0, muted: g1, accent: g0, accent2: g1,
                     light: g3, shadow: g1, dark: g0, titleBar: [g0], titleText: g3,
                     logo: .handheld, focusMark: .tri(g0), idleMark: .dotMark(g1), status: .hpBar, mono: true)
        p.pixelTitle = true
        p.frame = .rounded(3)
        p.focus = .box
        p.backdrop = .dotGrid; p.pattern = g2
        p.buttons = .rounded
        p.buttonFace = g2; p.buttonInk = g0; p.activeFace = g0; p.activeInk = g3
        p.outer = rgb(0.42, 0.42, 0.5); p.outerWidth = 8; p.outerRadius = 8
        return p
    }()

    /// 8-bit adventure: black screen, white double-line rounded text boxes, gold outline on the
    /// current quest, hearts and a six-digit score.
    static let nes8: Palette = {
        var p = base(face: .black, card: .black, ink: .white, muted: rgb(0.72, 0.72, 0.72),
                     accent: rgb(0.98, 0.75, 0.2), accent2: rgb(0.95, 0.35, 0.3), light: .white, shadow: .white, dark: .white,
                     titleBar: [.black], titleText: .white, logo: .heart(rgb(0.9, 0.15, 0.15)),
                     focusMark: .tri(.white), idleMark: .dotMark(rgb(0.4, 0.4, 0.4)), status: .hearts)
        p.pixelTitle = true
        p.frame = .double(5)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = .black; p.buttonInk = .white; p.activeFace = .white; p.activeInk = .black
        return p
    }()

    /// Maze arcade cabinet: black field, double neon-blue rounded walls, pellets as quest marks,
    /// red 1UP and white score, a yellow outline on the current quest.
    static let arcade: Palette = {
        let wall = rgb(0.13, 0.13, 0.87), peach = rgb(1, 0.72, 0.6)
        var p = base(face: .black, card: .black, ink: .white, muted: rgb(0.75, 0.75, 0.75),
                     accent: rgb(1, 1, 0), accent2: rgb(1, 0.72, 0.82), light: wall, shadow: wall, dark: wall,
                     titleBar: [.black], titleText: .white, logo: .joystick,
                     focusMark: .powerPellet(peach), idleMark: .pellet(peach), status: .arcade)
        p.pixelTitle = true
        p.frame = .double(6)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = .black; p.buttonInk = rgb(1, 1, 0); p.activeFace = rgb(1, 1, 0); p.activeInk = .black
        return p
    }()

    /// Falling-blocks puzzle: dark well, a band of beveled blocks under the title, block marks,
    /// LINES and LEVEL counters.
    static let blocks: Palette = {
        var p = base(face: rgb(0.05, 0.05, 0.14), card: rgb(0.10, 0.10, 0.24), ink: .white, muted: rgb(0.68, 0.7, 0.82),
                     accent: rgb(0, 0.85, 0.95), accent2: rgb(0.95, 0.8, 0.1), light: rgb(0.5, 0.5, 0.72), shadow: rgb(0.35, 0.35, 0.55), dark: nil,
                     titleBar: [rgb(0.05, 0.05, 0.14)], titleText: .white, logo: .tPiece,
                     focusMark: .block(rgb(0, 0.8, 0.9), rgb(0.6, 1, 1), rgb(0, 0.45, 0.55)),
                     idleMark: .block(rgb(0.4, 0.4, 0.5), rgb(0.6, 0.6, 0.7), rgb(0.22, 0.22, 0.3)), status: .tetris)
        p.pixelTitle = true
        p.band = .blocks
        p.frame = .outline(2)
        p.focus = .box
        p.buttonFace = rgb(0.2, 0.2, 0.4); p.buttonInk = .white; p.activeFace = rgb(0, 0.5, 0.6)
        return p
    }()

    /// 16-bit console: black and red, chrome gradient title in heavy italics, red stripes,
    /// speed chevrons, bold italic SCORE / TIME / QUESTS.
    static let mega16: Palette = {
        let red = rgb(0.9, 0.12, 0.12)
        var p = base(face: rgb(0.06, 0.06, 0.07), card: rgb(0.13, 0.13, 0.15), ink: .white, muted: rgb(0.68, 0.68, 0.68),
                     accent: red, accent2: rgb(0.95, 0.8, 0.15), light: rgb(0.4, 0.4, 0.42), shadow: rgb(0.35, 0.35, 0.38), dark: nil,
                     titleBar: [rgb(0.42, 0.43, 0.47), rgb(0.08, 0.08, 0.09)], titleText: .white,
                     logo: .controller, focusMark: .chevrons(red), idleMark: .chevrons(rgb(0.4, 0.4, 0.42)), status: .sega)
        p.titleFont = .system(size: 14, weight: .black).italic()
        p.chromeFont = .system(size: 10, weight: .heavy).italic()
        p.band = .stripes([red, rgb(0.55, 0.05, 0.05)])
        p.frame = .outline(1)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = rgb(0.2, 0.2, 0.22); p.buttonInk = .white; p.activeFace = red; p.activeInk = .white
        p.dark = rgb(0.45, 0.45, 0.48)
        return p
    }()

    /// Pastel 16-bit RPG: gray console shell, lavender title with four color dots, blue menu
    /// boxes with white rounded borders, gold outline on the current quest, HP bar.
    static let snes16: Palette = {
        let blue = rgb(0.14, 0.22, 0.58)
        var p = base(face: rgb(0.80, 0.80, 0.84), card: blue, ink: .white, muted: rgb(0.78, 0.82, 0.95),
                     accent: rgb(0.98, 0.85, 0.4), accent2: rgb(0.98, 0.85, 0.4), light: .white, shadow: .white, dark: rgb(0.3, 0.28, 0.42),
                     titleBar: [rgb(0.42, 0.36, 0.62)], titleText: .white,
                     focusMark: .tri(.white), idleMark: .dotMark(rgb(0.5, 0.56, 0.82)), status: .rpg)
        p.pixelTitle = true
        p.decor = .abxy
        p.faceInk = rgb(0.22, 0.2, 0.32)
        p.frame = .rounded(4)
        p.focus = .box
        p.buttons = .pill
        p.buttonFace = rgb(0.42, 0.36, 0.62); p.buttonInk = .white; p.activeFace = rgb(0.25, 0.21, 0.42); p.activeInk = .white
        p.statusFill = blue
        p.outer = rgb(0.64, 0.64, 0.70); p.outerWidth = 5; p.outerRadius = 10
        return p
    }()

    // MARK: Gadgets

    /// Cassette player: charcoal body, sunset stripes, orange italic lettering, reels as marks,
    /// silver piano-key buttons, mechanical tape counter.
    static let walkman: Palette = {
        let orange = rgb(0.98, 0.55, 0.12)
        var p = base(face: rgb(0.19, 0.20, 0.22), card: rgb(0.26, 0.27, 0.30), ink: rgb(0.95, 0.94, 0.9), muted: rgb(0.7, 0.7, 0.68),
                     accent: orange, accent2: rgb(0.98, 0.75, 0.2), light: rgb(0.4, 0.41, 0.44), shadow: rgb(0.36, 0.37, 0.4), dark: rgb(0.05, 0.05, 0.05),
                     titleBar: [rgb(0.12, 0.12, 0.13)], titleText: orange, logo: .cassette,
                     focusMark: .reel(orange), idleMark: .reel(rgb(0.55, 0.55, 0.55)), status: .tape)
        p.titleFont = .system(size: 13, weight: .heavy).italic()
        p.band = .stripes([orange, rgb(0.98, 0.78, 0.2), rgb(0.85, 0.25, 0.15)])
        p.frame = .rounded(4)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = rgb(0.74, 0.75, 0.77); p.buttonInk = rgb(0.1, 0.1, 0.1); p.activeFace = orange; p.activeInk = .black
        return p
    }()

    /// Brick phone: navy plastic around a green-gray LCD, signal bars and centered name in pixel
    /// letters, an inverted row for the current quest, battery and Menu softkey.
    static let nokia: Palette = {
        let lcd = rgb(0.64, 0.73, 0.54), ink = rgb(0.1, 0.14, 0.08)
        var p = base(face: lcd, card: lcd, ink: ink, muted: rgb(0.24, 0.3, 0.2), accent: ink, accent2: ink,
                     light: lcd, shadow: ink, dark: nil, titleBar: [lcd], titleText: ink,
                     focusMark: .tri(lcd), idleMark: .dotMark(rgb(0.3, 0.37, 0.25)), status: .nokia)
        p.questFont = .system(size: 13, weight: .bold)
        p.pixelTitle = true
        p.titleLayout = .centered
        p.decor = .signal
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = ink; p.selectionInk = lcd
        p.buttons = .flat
        p.buttonFace = lcd; p.buttonInk = ink; p.activeFace = ink; p.activeInk = lcd
        p.backdrop = .dotGrid; p.pattern = ink.opacity(0.07)
        p.outer = rgb(0.15, 0.19, 0.32); p.outerWidth = 10; p.outerRadius = 14
        return p
    }()

    /// Solar calculator: dark plastic, pixel model name and four solar cells, gray LCD boxes,
    /// orange function-key outline on the current quest, seven-segment XP with faint unlit segments.
    static let calculator: Palette = {
        let lcd = rgb(0.72, 0.76, 0.66), ink = rgb(0.08, 0.09, 0.07)
        var p = base(face: rgb(0.2, 0.21, 0.23), card: lcd, ink: ink, muted: rgb(0.3, 0.32, 0.28),
                     accent: rgb(0.95, 0.55, 0.2), accent2: rgb(0.3, 0.32, 0.28), light: rgb(0.35, 0.35, 0.37), shadow: rgb(0.1, 0.1, 0.1), dark: rgb(0.05, 0.05, 0.05),
                     titleBar: [rgb(0.2, 0.21, 0.23)], titleText: rgb(0.85, 0.85, 0.85), title: "CP-95 SOLAR",
                     focusMark: .tri(ink), idleMark: .dotMark(rgb(0.4, 0.42, 0.38)), status: .calc, mono: true)
        p.pixelTitle = true
        p.trailingDecor = .solar
        p.shortTitle = "CP-95"
        p.faceInk = rgb(0.9, 0.9, 0.9)
        p.frame = .rounded(3)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = rgb(0.38, 0.39, 0.42); p.buttonInk = .white; p.activeFace = rgb(0.95, 0.55, 0.2); p.activeInk = .black
        p.statusFill = lcd
        p.outer = rgb(0.12, 0.12, 0.13); p.outerWidth = 4; p.outerRadius = 10
        return p
    }()

    /// Pocket pet toy: pink egg shell with sparkles, small gray LCD boxes, an original blob pet
    /// on the current quest, eggs on the rest, heart meter and age.
    static let pocketpet: Palette = {
        let lcd = rgb(0.78, 0.82, 0.72), ink = rgb(0.13, 0.15, 0.11), magenta = rgb(0.78, 0.22, 0.48)
        var p = base(face: rgb(0.98, 0.80, 0.86), card: lcd, ink: ink, muted: rgb(0.33, 0.36, 0.3),
                     accent: magenta, accent2: rgb(0.33, 0.36, 0.3), light: .white, shadow: rgb(0.45, 0.4, 0.43), dark: rgb(0.5, 0.15, 0.32),
                     titleBar: [rgb(0.98, 0.80, 0.86)], titleText: rgb(0.5, 0.08, 0.3),
                     logo: .pet(rgb(0.5, 0.08, 0.3)), focusMark: .pet(ink), idleMark: .egg(rgb(0.33, 0.36, 0.3)), status: .pet)
        p.pixelTitle = true
        p.titleLayout = .centered
        p.faceInk = rgb(0.4, 0.08, 0.25)
        p.frame = .rounded(6)
        p.focus = .box
        p.buttons = .pill
        p.buttonFace = magenta; p.buttonInk = .white; p.activeFace = rgb(0.45, 0.08, 0.27); p.activeInk = .white
        p.backdrop = .sparkles; p.pattern = .white.opacity(0.6); p.gradientEnd = rgb(0.96, 0.72, 0.82)
        p.statusFill = lcd
        p.outer = rgb(0.95, 0.58, 0.72); p.outerWidth = 10; p.outerRadius = 24
        return p
    }()

    /// Red handheld encyclopedia (original design): blue lens and three LEDs in the title, green
    /// screens for quests, yellow outline on the current one, No.### counter.
    static let fieldguide: Palette = {
        let screen = rgb(0.70, 0.85, 0.68), ink = rgb(0.08, 0.12, 0.08)
        var p = base(face: rgb(0.80, 0.11, 0.14), card: screen, ink: ink, muted: rgb(0.27, 0.35, 0.27),
                     accent: rgb(0.98, 0.85, 0.25), accent2: rgb(0.2, 0.4, 0.25), light: rgb(0.95, 0.4, 0.4), shadow: rgb(0.25, 0.05, 0.05), dark: rgb(0.25, 0.05, 0.05),
                     titleBar: [rgb(0.66, 0.07, 0.1)], titleText: .white,
                     focusMark: .tri(ink), idleMark: .dotMark(rgb(0.35, 0.45, 0.35)), status: .dex)
        p.pixelTitle = true
        p.decor = .leds
        p.faceInk = .white
        p.frame = .rounded(4)
        p.focus = .box
        p.buttons = .pill
        p.buttonFace = rgb(0.18, 0.18, 0.2); p.buttonInk = .white; p.activeFace = rgb(0.98, 0.85, 0.25); p.activeInk = .black
        p.statusFill = screen
        p.outer = rgb(0.62, 0.05, 0.08); p.outerWidth = 6; p.outerRadius = 10
        return p
    }()

    // MARK: Screens & net

    /// VCR on-screen display: bright blue screen with scanlines, white pixel PLAY and SP,
    /// white bar on the current quest, tape counter and tracking bar.
    static let vhs: Palette = {
        let blue = rgb(0.08, 0.16, 0.85)
        var p = base(face: blue, card: rgb(0.05, 0.1, 0.62), ink: .white, muted: rgb(0.8, 0.85, 1),
                     accent: .white, accent2: .white, light: .white, shadow: rgb(0.7, 0.75, 1), dark: nil,
                     titleBar: [blue], titleText: .white, title: "PLAY", logo: .tri(.white),
                     focusMark: .tri(blue), idleMark: .dotMark(rgb(0.75, 0.8, 1)), status: .vhs, mono: true)
        p.questFont = .system(size: 13, weight: .bold)
        p.bodyFont = .system(size: 12, weight: .medium)
        p.pixelTitle = true
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = .white; p.selectionInk = blue
        p.buttons = .flat
        p.buttonFace = rgb(0.05, 0.1, 0.62); p.buttonInk = .white; p.activeFace = .white; p.activeInk = blue
        p.backdrop = .scanlines; p.pattern = .black.opacity(0.12)
        return p
    }()

    /// TV teletext page: black, white P100 and yellow title in pixel letters, mosaic band,
    /// blue row with yellow text for the current quest, four colored keys.
    static let teletext: Palette = {
        var p = base(face: .black, card: rgb(0.1, 0.1, 0.1), ink: .white, muted: .cyan,
                     accent: .yellow, accent2: .cyan, light: .white, shadow: rgb(0.45, 0.45, 0.45), dark: nil,
                     titleBar: [.black], titleText: .yellow,
                     focusMark: .tri(.yellow), idleMark: .dotMark(.cyan), status: .fastext)
        p.questFont = .system(size: 13, weight: .bold)
        p.chromeFont = .system(size: 10, weight: .heavy, design: .monospaced)
        p.pixelTitle = true
        p.decor = .teletext
        p.band = .mosaic
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = rgb(0, 0, 0.9); p.selectionInk = .yellow
        p.buttons = .flat
        p.buttonFace = .cyan; p.buttonInk = .black; p.activeFace = .yellow; p.activeInk = .black
        return p
    }()

    /// 2000s messenger buddy list: sky-blue gradient title, rounded window, a group header,
    /// green buddy on the current quest, gray on the rest, Online dot.
    static let messenger: Palette = {
        let ink = rgb(0.07, 0.1, 0.2)
        var p = base(face: rgb(0.93, 0.96, 1.0), card: .white, ink: ink, muted: rgb(0.38, 0.42, 0.5),
                     accent: rgb(0.25, 0.5, 0.85), accent2: rgb(0.2, 0.5, 0.25), light: .white, shadow: rgb(0.62, 0.72, 0.86), dark: rgb(0.45, 0.58, 0.78),
                     titleBar: [rgb(0.18, 0.40, 0.78), rgb(0.40, 0.62, 0.92)], titleText: .white, title: "Checkpoint",
                     logo: .buddies, focusMark: .buddy(rgb(0.2, 0.68, 0.2)), idleMark: .buddy(rgb(0.62, 0.64, 0.68)), status: .messenger)
        p.titleFont = .custom("Tahoma", size: 12).weight(.bold)
        p.chromeFont = .custom("Tahoma", size: 10).weight(.bold)
        p.questFont = .custom("Tahoma", size: 13).weight(.bold)
        p.bodyFont = .custom("Tahoma", size: 12)
        p.frame = .rounded(5)
        p.focus = .invert
        p.selection = rgb(0.80, 0.88, 0.99); p.selectionInk = ink
        p.buttons = .rounded
        p.buttonFace = rgb(0.88, 0.93, 1.0); p.buttonInk = rgb(0.1, 0.2, 0.45); p.activeFace = rgb(0.6, 0.75, 0.95); p.activeInk = ink
        p.listHeader = "▾ Quests (%d/3)"
        p.outerRadius = 8
        return p
    }()

    /// Classic MP3 player skin: metal frame, gold pinstripe title, black playlist with green text,
    /// blue selected row, pause marks, green time digits and a seek bar.
    static let amp: Palette = {
        let green = rgb(0.0, 0.88, 0.0)
        var p = base(face: rgb(0.04, 0.04, 0.06), card: .black, ink: green, muted: rgb(0.0, 0.62, 0.0),
                     accent: green, accent2: rgb(0.0, 0.62, 0.0), light: rgb(0.4, 0.4, 0.46), shadow: rgb(0.25, 0.25, 0.3), dark: rgb(0.1, 0.1, 0.12),
                     titleBar: [rgb(0.22, 0.22, 0.28)], titleText: rgb(0.95, 0.85, 0.5),
                     focusMark: .tri(.white), idleMark: .pause(rgb(0.0, 0.5, 0.0)), status: .amp, mono: true)
        p.questFont = .system(size: 13, weight: .semibold)
        p.bodyFont = .system(size: 12)
        p.pixelTitle = true
        p.titleLayout = .pinstripes
        p.pattern = rgb(0.75, 0.62, 0.2)
        p.titleChip = rgb(0.22, 0.22, 0.28)
        p.frame = .outline(1)
        p.focus = .invert
        p.selection = rgb(0, 0, 0.78); p.selectionInk = .white
        p.buttons = .rounded
        p.buttonFace = rgb(0.3, 0.3, 0.36); p.buttonInk = rgb(0.88, 0.88, 0.88); p.activeFace = rgb(0.75, 0.62, 0.2); p.activeInk = .black
        p.statusFill = .black
        p.outer = rgb(0.22, 0.22, 0.28); p.outerWidth = 4
        return p
    }()

    /// 2002 Flash intro: dark navy-to-purple gradient with sparkles, tiny pixel lettering in cyan,
    /// glowing rounded boxes, glossy orange pills, LOADING bar and a skip-intro link.
    static let flash: Palette = {
        let orange = rgb(1, 0.55, 0.1), cyan = rgb(0.2, 0.85, 1)
        var p = base(face: rgb(0.05, 0.06, 0.12), card: rgb(0.10, 0.12, 0.22), ink: .white, muted: rgb(0.65, 0.72, 0.85),
                     accent: orange, accent2: cyan, light: rgb(0.4, 0.5, 0.7), shadow: rgb(0.25, 0.45, 0.65), dark: rgb(0.6, 0.3, 0.05),
                     titleBar: [rgb(0.08, 0.1, 0.2), rgb(0.22, 0.08, 0.32)], titleText: cyan,
                     logo: .star(orange), focusMark: .star(orange), idleMark: .diamond(rgb(0.3, 0.6, 0.75)), status: .loading)
        p.questFont = .custom("Verdana", size: 12).weight(.bold)
        p.bodyFont = .custom("Verdana", size: 11)
        p.chromeFont = .custom("Verdana", size: 9).weight(.bold)
        p.pixelTitle = true
        p.frame = .rounded(8)
        p.focus = .box
        p.buttons = .pill
        p.buttonFace = orange; p.buttonInk = .black; p.activeFace = cyan; p.activeInk = .black
        p.backdrop = .sparkles; p.pattern = cyan.opacity(0.35); p.gradientEnd = rgb(0.14, 0.06, 0.22)
        p.outerRadius = 10
        return p
    }()
}

// MARK: - Pixel art for the 0.3.0 themes (all original)

extension PixelArt {
    static let empty = PixelArt(rows: [], colors: [:])

    static func tri(_ c: Color) -> PixelArt {
        PixelArt(rows: ["c....", "cc...", "ccc..", "cccc.", "ccc..", "cc...", "c...."], colors: ["c": c])
    }

    static func dotMark(_ c: Color) -> PixelArt {
        PixelArt(rows: [".....", ".....", ".ccc.", ".ccc.", ".ccc.", ".....", "....."], colors: ["c": c])
    }

    static func solid(_ c: Color, w: Int, h: Int) -> PixelArt {
        PixelArt(rows: Array(repeating: String(repeating: "c", count: w), count: h), colors: ["c": c])
    }

    static func block(_ m: Color, _ l: Color, _ d: Color) -> PixelArt {
        PixelArt(rows: ["llllllld", "lmmmmmmd", "lmmmmmmd", "lmmmmmmd", "lmmmmmmd", "lmmmmmmd", "lmmmmmmd", "dddddddd"],
                 colors: ["l": l, "m": m, "d": d])
    }

    static func heart(_ c: Color) -> PixelArt {
        PixelArt(rows: [".rr.rr.", "rwrrrrr", "rrrrrrr", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..."],
                 colors: ["r": c, "w": .white])
    }

    static func heartEmpty(_ c: Color) -> PixelArt {
        PixelArt(rows: [".cc.cc.", "c..c..c", "c.....c", "c.....c", ".c...c.", "..c.c..", "...c..."], colors: ["c": c])
    }

    static func pellet(_ c: Color) -> PixelArt {
        PixelArt(rows: [".......", ".......", "..cc...", "..cc...", ".......", ".......", "......."], colors: ["c": c])
    }

    static func powerPellet(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..ccc..", ".ccccc.", "ccccccc", "ccccccc", "ccccccc", ".ccccc.", "..ccc.."], colors: ["c": c])
    }

    static func reel(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..ccc..", ".c...c.", "c..c..c", "c.ccc.c", "c..c..c", ".c...c.", "..ccc.."], colors: ["c": c])
    }

    static func buddy(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..ccc..", ".ccccc.", ".ccccc.", "..ccc..", ".......", ".ccccc.", "ccccccc", "ccccccc"], colors: ["c": c])
    }

    static func chevrons(_ c: Color) -> PixelArt {
        PixelArt(rows: ["cc..cc..", ".cc..cc.", "..cc..cc", ".cc..cc.", "cc..cc.."], colors: ["c": c])
    }

    static func pause(_ c: Color) -> PixelArt {
        PixelArt(rows: Array(repeating: ".cc.cc.", count: 7), colors: ["c": c])
    }

    static func star(_ c: Color) -> PixelArt {
        PixelArt(rows: ["...c...", "...c...", "..ccc..", "cccwccc", "..ccc..", "...c...", "...c..."], colors: ["c": c, "w": .white])
    }

    static func diamond(_ c: Color) -> PixelArt {
        PixelArt(rows: [".......", "...c...", "..ccc..", ".ccccc.", "..ccc..", "...c...", "......."], colors: ["c": c])
    }

    static func pet(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..ccccc..", ".c.....c.", "c..c.c..c", "c.......c", "c..ccc..c", ".c.....c.", "..ccccc..", ".cc...cc."],
                 colors: ["c": c])
    }

    static func egg(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..ccc..", ".c...c.", "c.....c", "c.c...c", "c...c.c", "c.....c", ".c...c.", "..ccc.."], colors: ["c": c])
    }

    private static let radioDark = Color(red: 0.25, green: 0.25, blue: 0.25)

    static let radioOn = PixelArt(rows: ["..kkk..", ".kwwwk.", "kwkkkwk", "kwkkkwk", "kwkkkwk", ".kwwwk.", "..kkk.."],
                                  colors: ["k": radioDark, "w": .white])
    static let radioOff = PixelArt(rows: ["..kkk..", ".kwwwk.", "kwwwwwk", "kwwwwwk", "kwwwwwk", ".kwwwk.", "..kkk.."],
                                   colors: ["k": radioDark, "w": .white])

    static let cursorArrow = PixelArt(rows: [
        "k......",
        "kk.....",
        "kwk....",
        "kwwk...",
        "kwwwk..",
        "kwwwwk.",
        "kwwkkkk",
        "kk.kwk.",
        "k...kwk",
        ".....k.",
    ], colors: ["k": .black, "w": .white])

    static let document = PixelArt(rows: [
        "kkkkkk.",
        "kwwwwkk",
        "kwkkwwk",
        "kwwwwwk",
        "kwkkkwk",
        "kwwwwwk",
        "kwkkkwk",
        "kwwwwwk",
        "kkkkkkk",
    ], colors: ["k": .black, "w": .white])

    static let handheld = PixelArt(rows: [
        "bbbbbbb",
        "bsssssb",
        "bsssssb",
        "bsssssb",
        "bbbbbbb",
        "bkbbbkb",
        "kkkbkbb",
        "bkbbbbb",
        "bbbbbbb",
    ], colors: ["b": Color(red: 0.55, green: 0.67, blue: 0.06), "s": Color(red: 0.19, green: 0.38, blue: 0.19),
                "k": Color(red: 0.06, green: 0.22, blue: 0.06)])

    static let joystick = PixelArt(rows: [
        "..rrr..",
        ".rrwrr.",
        "..rrr..",
        "...s...",
        "...s...",
        ".kkkkk.",
        "kkkkkkk",
    ], colors: ["r": Color(red: 0.95, green: 0.15, blue: 0.15), "w": .white, "s": Color(red: 0.75, green: 0.75, blue: 0.75),
                "k": Color(red: 0.13, green: 0.13, blue: 0.87)])

    static let controller = PixelArt(rows: [
        ".sssssss.",
        "sksssrsrs",
        "kkksssrss",
        "sksssssss",
        ".ss...ss.",
    ], colors: ["s": Color(red: 0.75, green: 0.76, blue: 0.8), "k": Color(red: 0.1, green: 0.1, blue: 0.12),
                "r": Color(red: 0.9, green: 0.12, blue: 0.12)])

    static let tPiece: PixelArt = {
        let rows = ["LLMLLMLLM", "LMDLMDLMD", "MDDMDDMDD", "...LLM...", "...LMD...", "...MDD..."]
        return PixelArt(rows: rows, colors: ["L": Color(red: 0.85, green: 0.6, blue: 1), "M": Color(red: 0.65, green: 0.25, blue: 0.85),
                                             "D": Color(red: 0.38, green: 0.1, blue: 0.5)])
    }()

    static let cassette = PixelArt(rows: [
        "ssssssssss",
        "soooooooos",
        "sokkookkos",
        "sokkookkos",
        "soooooooos",
        ".ssssssss.",
    ], colors: ["s": Color(red: 0.8, green: 0.8, blue: 0.82), "o": Color(red: 0.98, green: 0.55, blue: 0.12),
                "k": Color(red: 0.1, green: 0.1, blue: 0.1)])

    static let buddies = PixelArt(rows: [
        "..gggbbb..",
        ".gggggbbb.",
        ".gggggbbb.",
        "..gggbbb..",
        "..........",
        ".gggggbbb.",
        "gggggggbbb",
        "gggggggbbb",
    ], colors: ["g": Color(red: 0.3, green: 0.85, blue: 0.3), "b": Color(red: 0.6, green: 0.8, blue: 1)])
}
