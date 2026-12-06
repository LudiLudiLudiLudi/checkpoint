import SwiftUI

// The 0.4.0 "Hits" group: a 16-bit soccer game, a top-down crime city, an 80s EGA adventure
// and an ICQ-style pager. Each starts from a written reference (ThemeID.reference). Names and
// artwork are original and drawn in code; nothing is copied from the products they recall.

private func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color { Color(red: r, green: g, blue: b) }

extension Palette {
    /// 16-bit soccer: mown-stripe grass, white pitch lines around navy scoreboard cards,
    /// a ball on the current quest, HOME score / AWAY open quests and a match clock.
    static let pitch94: Palette = {
        let navy = rgb(0.04, 0.08, 0.24), yellow = rgb(1, 0.86, 0.12)
        var p = Palette(accent: yellow, accent2: rgb(0.55, 0.92, 0.45),
                        face: rgb(0.12, 0.42, 0.14), card: navy, ink: .white, muted: rgb(0.74, 0.80, 0.92),
                        light: .white, shadow: .white.opacity(0.85), dark: .white,
                        titleBar: [navy], titleText: yellow,
                        titleFont: .system(size: 12, weight: .heavy), chromeFont: .system(size: 10, weight: .heavy),
                        questFont: .system(size: 13, weight: .semibold), bodyFont: .system(size: 12),
                        title: "PITCH 94", logo: .ball, focusMark: .ball, idleMark: .dotMark(rgb(0.74, 0.80, 0.92)),
                        status: .scoreboard)
        p.pixelTitle = true
        p.shortTitle = "P94"
        p.faceInk = .white
        p.band = .stripes([.white])
        p.frame = .outline(1)
        p.focus = .box
        p.buttons = .rounded
        p.buttonFace = rgb(0.10, 0.18, 0.45); p.buttonInk = .white; p.activeFace = yellow; p.activeInk = .black
        p.backdrop = .pitch; p.pattern = rgb(0.16, 0.50, 0.18)
        p.statusFill = .black
        return p
    }()

    /// Top-down 90s crime city: asphalt body, a dashed road under the title, a yellow mission
    /// arrow on the current quest, big green $ cash, a multiplier and five wanted stars.
    static let wantedcity: Palette = {
        let yellow = rgb(1, 0.82, 0.1)
        var p = Palette(accent: yellow, accent2: rgb(0.45, 0.88, 0.40),
                        face: rgb(0.15, 0.15, 0.16), card: rgb(0.22, 0.22, 0.24), ink: .white, muted: rgb(0.72, 0.72, 0.74),
                        light: rgb(0.45, 0.45, 0.47), shadow: rgb(0.42, 0.42, 0.44), dark: rgb(0.05, 0.05, 0.05),
                        titleBar: [rgb(0.06, 0.06, 0.07)], titleText: yellow,
                        titleFont: .system(size: 12, weight: .black), chromeFont: .system(size: 10, weight: .heavy),
                        questFont: .system(size: 13, weight: .semibold), bodyFont: .system(size: 12),
                        title: "WANTED CITY", logo: .car, focusMark: .missionArrow(yellow), idleMark: .dotMark(rgb(0.5, 0.5, 0.52)),
                        status: .wanted)
        p.pixelTitle = true
        p.shortTitle = "WC"
        p.band = .road
        p.frame = .outline(2)
        p.focus = .box
        p.buttons = .flat
        p.buttonFace = rgb(0.30, 0.30, 0.32); p.buttonInk = .white; p.activeFace = yellow; p.activeInk = .black
        p.statusFill = .black
        return p
    }()

    /// 80s EGA adventure: EGA blue screen, white menu bar with black lettering, white message
    /// boxes inside a red double border, a cocktail on the current quest, "Score: x of y" line.
    static let lounge87: Palette = {
        let blue = rgb(0, 0, 0.67), red = rgb(0.67, 0, 0)
        var p = Palette(accent: rgb(1, 0.33, 1), accent2: rgb(0.67, 0, 0.67),
                        face: blue, card: .white, ink: .black, muted: rgb(0.33, 0.33, 0.33),
                        light: red, shadow: red, dark: red,
                        titleBar: [.white], titleText: .black,
                        titleFont: .system(size: 12, weight: .bold, design: .monospaced),
                        chromeFont: .system(size: 10, weight: .bold, design: .monospaced),
                        questFont: .system(size: 13, weight: .semibold), bodyFont: .system(size: 12),
                        title: "Lounge Lizard 87", logo: .cocktail, focusMark: .cocktail, idleMark: .dotMark(rgb(0.33, 0.33, 0.33)),
                        status: .agi)
        p.faceInk = .white
        p.frame = .double(0)
        p.focus = .box
        p.buttons = .flat
        p.buttonFace = .white; p.buttonInk = .black; p.activeFace = .black; p.activeInk = .white
        p.statusFill = .white
        p.outer = .black; p.outerWidth = 3
        return p
    }()

    /// ICQ-style pager: green title, white contact list grouped under "Online", green flower on
    /// the current quest, red (away) flowers on the rest, light green selection, status button.
    static let uhoh: Palette = {
        let ink = rgb(0.05, 0.09, 0.04)
        var p = Palette(accent: rgb(0.20, 0.55, 0.12), accent2: rgb(0.20, 0.45, 0.12),
                        face: .white, card: .white, ink: ink, muted: rgb(0.40, 0.43, 0.38),
                        light: .white, shadow: rgb(0.66, 0.74, 0.58), dark: rgb(0.30, 0.45, 0.20),
                        titleBar: [rgb(0.18, 0.42, 0.09), rgb(0.34, 0.60, 0.18)], titleText: .white,
                        titleFont: .custom("Tahoma", size: 12).weight(.bold), chromeFont: .custom("Tahoma", size: 10).weight(.bold),
                        questFont: .custom("Tahoma", size: 13).weight(.bold), bodyFont: .custom("Tahoma", size: 12),
                        title: "Uh-Oh! Pager", logo: .flower(rgb(0.35, 0.80, 0.20)),
                        focusMark: .flower(rgb(0.25, 0.70, 0.15)), idleMark: .flower(rgb(0.85, 0.20, 0.15)),
                        status: .icq)
        p.frame = .rounded(3)
        p.focus = .invert
        p.selection = rgb(0.82, 0.93, 0.74); p.selectionInk = ink
        p.buttons = .rounded
        p.buttonFace = rgb(0.92, 0.95, 0.88); p.buttonInk = rgb(0.10, 0.25, 0.05)
        p.activeFace = rgb(0.62, 0.82, 0.48); p.activeInk = .black
        p.listHeader = "▾ Online (%d)"
        p.outerRadius = 5
        return p
    }()
}

// MARK: - Pixel art (original)

extension PixelArt {
    /// Classic black-and-white panel ball.
    static let ball = PixelArt(rows: [
        "..kkk..",
        ".kwwwk.",
        "kwkkkwk",
        "kwkkkwk",
        "kwwkwwk",
        ".kwwwk.",
        "..kkk..",
    ], colors: ["k": .black, "w": .white])

    /// Top-down red car with a windscreen and headlights.
    static let car = PixelArt(rows: [
        ".yrrry.",
        ".rrrrr.",
        ".rcccr.",
        ".rrrrr.",
        "krrrrrk",
        ".rrrrr.",
        ".rcccr.",
        "krrrrrk",
    ], colors: ["r": Color(red: 0.85, green: 0.12, blue: 0.1), "c": Color(red: 0.55, green: 0.8, blue: 0.95),
                "y": Color(red: 1, green: 0.9, blue: 0.4), "k": .black])

    /// Mission arrow: a fat outlined arrow pointing right.
    static func missionArrow(_ c: Color) -> PixelArt {
        PixelArt(rows: ["...k...", "...ck..", "kkkcck.", "kccccck", "kkkcck.", "...ck..", "...k..."],
                 colors: ["c": c, "k": .black])
    }

    /// Wanted star, lit or dark.
    static func wantedStar(_ c: Color) -> PixelArt {
        PixelArt(rows: ["...c...", "..ccc..", "ccccccc", ".ccccc.", "..ccc..", ".cc.cc.", "c.....c"], colors: ["c": c])
    }

    /// Cocktail glass with an olive.
    static let cocktail = PixelArt(rows: [
        "wwwwwww",
        ".wmmmw.",
        "..wgw..",
        "...w...",
        "...w...",
        "...w...",
        ".wwwww.",
    ], colors: ["w": Color(red: 0.6, green: 0.6, blue: 0.6), "m": Color(red: 1, green: 0.33, blue: 1),
                "g": Color(red: 0.2, green: 0.6, blue: 0.1)])

    /// Six-petal status flower with a yellow center.
    static func flower(_ c: Color) -> PixelArt {
        PixelArt(rows: ["..c.c..", ".ccccc.", "cccyccc", ".cyyyc.", "cccyccc", ".ccccc.", "..c.c.."],
                 colors: ["c": c, "y": Color(red: 1, green: 0.85, blue: 0.2)])
    }
}
