import SwiftUI

// Shared retro building blocks for the 0.3.0 themes: a 5x7 pixel font, seven-segment digits,
// XP bars, title decorations, bands and backdrops. All drawn in code, no fonts or images copied.

// MARK: - Pixel font

/// Original 5x7 bitmap font (uppercase, digits, a few signs). Lowercase is drawn as uppercase.
/// Only used for fixed English chrome (titles, counters), never for quest text, so Hebrew is unaffected.
enum PixelFont {
    static let glyphs: [Character: [String]] = [
        "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
        "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
        "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
        "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
        "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
        "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
        "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
        "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
        "I": [".###.", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."],
        "J": ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
        "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
        "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
        "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
        "N": ["#...#", "#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#"],
        "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
        "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
        "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
        "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
        "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
        "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
        "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "#.#.#", ".#.#."],
        "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
        "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
        "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
        "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
        "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
        "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
        "3": ["#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###."],
        "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
        "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
        "6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
        "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
        "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
        "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
        " ": ["...", "...", "...", "...", "...", "...", "..."],
        ".": [".", ".", ".", ".", ".", ".", "#"],
        ":": [".", ".", "#", ".", ".", "#", "."],
        "!": ["#", "#", "#", "#", "#", ".", "#"],
        "-": ["...", "...", "...", "###", "...", "...", "..."],
        "/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
        "%": ["##..#", "##..#", "...#.", "..#..", ".#...", "#..##", "#..##"],
        "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
        "*": [".....", "#.#.#", ".###.", "#####", ".###.", "#.#.#", "....."],
        "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
        ">": ["#....", ".#...", "..#..", "...#.", "..#..", ".#...", "#...."],
        "<": ["....#", "...#.", "..#..", ".#...", "..#..", "...#.", "....#"],
        "$": ["..#..", ".####", "#.#..", ".###.", "..#.#", "####.", "..#.."],
        "'": ["#", "#", ".", ".", ".", ".", "."],
    ]

    static func glyph(_ c: Character) -> [String] {
        glyphs[Character(c.uppercased())] ?? glyphs[" "]!
    }

    /// Width in font pixels, with one pixel between letters.
    static func width(_ s: String) -> Int {
        let ws = s.map { glyph($0)[0].count }
        return ws.reduce(0, +) + max(ws.count - 1, 0)
    }
}

struct PixelText: View {
    let text: String
    var color: Color
    var scale: CGFloat = 2

    init(_ text: String, color: Color, scale: CGFloat = 2) {
        self.text = text
        self.color = color
        self.scale = scale
    }

    var body: some View {
        Canvas { ctx, _ in
            var x = 0
            for ch in text {
                let g = PixelFont.glyph(ch)
                for (y, row) in g.enumerated() {
                    for (dx, bit) in row.enumerated() where bit == "#" {
                        ctx.fill(Path(CGRect(x: CGFloat(x + dx) * scale, y: CGFloat(y) * scale, width: scale, height: scale)),
                                 with: .color(color))
                    }
                }
                x += g[0].count + 1
            }
        }
        .frame(width: CGFloat(PixelFont.width(text)) * scale, height: 7 * scale)
        .accessibilityElement()
        .accessibilityLabel(text)
    }
}

// MARK: - Seven-segment digits

/// Calculator / tape-counter digits drawn as segments. `ghost` paints unlit segments faintly, like an LCD.
struct SevenSeg: View {
    let text: String
    var color: Color
    var ghost: Color? = nil
    var digitWidth: CGFloat = 8
    var height: CGFloat = 14
    var thickness: CGFloat = 2

    private static let map: [Character: String] = [
        "0": "abcdef", "1": "bc", "2": "abdeg", "3": "abcdg", "4": "bcfg", "5": "acdfg",
        "6": "acdefg", "7": "abc", "8": "abcdefg", "9": "abcdfg", "-": "g", " ": "",
    ]

    var body: some View {
        let chars = Array(text)
        let gap: CGFloat = 2
        let width = chars.reduce(CGFloat(0)) { $0 + (($1 == "." || $1 == ":") ? thickness + gap : digitWidth + gap) }
        Canvas { ctx, _ in
            var x: CGFloat = 0
            for ch in chars {
                if ch == "." || ch == ":" {
                    let dots: [CGFloat] = ch == "." ? [height - thickness] : [height * 0.3, height * 0.65]
                    for y in dots { ctx.fill(Path(CGRect(x: x, y: y, width: thickness, height: thickness)), with: .color(color)) }
                    x += thickness + gap
                    continue
                }
                let on = SevenSeg.map[ch] ?? ""
                for seg in "abcdefg" {
                    let r = rect(seg, x: x)
                    if on.contains(seg) { ctx.fill(Path(r), with: .color(color)) }
                    else if let ghost { ctx.fill(Path(r), with: .color(ghost)) }
                }
                x += digitWidth + gap
            }
        }
        .frame(width: max(width - gap, 1), height: height)
        .accessibilityElement()
        .accessibilityLabel(text)
    }

    private func rect(_ seg: Character, x: CGFloat) -> CGRect {
        let w = digitWidth, h = height, t = thickness, half = h / 2
        switch seg {
        case "a": return CGRect(x: x + t, y: 0, width: w - 2 * t, height: t)
        case "b": return CGRect(x: x + w - t, y: t, width: t, height: half - t)
        case "c": return CGRect(x: x + w - t, y: half, width: t, height: half - t)
        case "d": return CGRect(x: x + t, y: h - t, width: w - 2 * t, height: t)
        case "e": return CGRect(x: x, y: half, width: t, height: half - t)
        case "f": return CGRect(x: x, y: t, width: t, height: half - t)
        default: return CGRect(x: x + t, y: half - t / 2, width: w - 2 * t, height: t)
        }
    }
}

// MARK: - XP bar

/// Progress toward the next level. Segmented (blocks) or solid, optional diagonal stripes.
struct LevelBar: View {
    let fraction: Double
    var segments = 0
    var fill: Color
    var trough: Color
    var border: Color
    var radius: CGFloat = 0
    var height: CGFloat = 8
    var stripes: Color? = nil

    var body: some View {
        GeometryReader { g in
            let inner = g.size.width - 4
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: radius).fill(trough)
                if segments > 0 {
                    let lit = Int((fraction * Double(segments)).rounded())
                    HStack(spacing: 1) {
                        ForEach(0..<segments, id: \.self) { i in
                            Rectangle().fill(i < lit ? fill : .clear)
                        }
                    }
                    .padding(2)
                } else if fraction > 0 {
                    RoundedRectangle(cornerRadius: max(radius - 1, 0)).fill(fill)
                        .overlay {
                            if let stripes {
                                Canvas { ctx, size in
                                    var x: CGFloat = -size.height
                                    while x < size.width {
                                        var p = Path()
                                        p.move(to: .init(x: x, y: size.height)); p.addLine(to: .init(x: x + size.height, y: 0))
                                        p.addLine(to: .init(x: x + size.height + 2, y: 0)); p.addLine(to: .init(x: x + 2, y: size.height))
                                        ctx.fill(p, with: .color(stripes))
                                        x += 6
                                    }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: max(radius - 1, 0)))
                            }
                        }
                        .frame(width: max(inner * fraction, 2))
                        .padding(2)
                }
                RoundedRectangle(cornerRadius: radius).strokeBorder(border, lineWidth: 1)
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel("Level progress \(Int(fraction * 100)) percent")
    }
}

// MARK: - Title decorations

struct DecorView: View {
    let decor: Decor
    var theme = Theme.current

    var body: some View {
        let p = Theme.palette
        switch decor {
        case .none:
            EmptyView()
        case .controlMenu:
            // 3.1 control-menu box: gray square, white bar with a dark edge.
            ZStack {
                Color(red: 0.75, green: 0.75, blue: 0.75)
                Rectangle().fill(.white).frame(width: 10, height: 3)
                    .overlay(Rectangle().stroke(.black, lineWidth: 1))
            }
            .frame(width: 18, height: 18)
            .overlay(Rectangle().strokeBorder(.black, lineWidth: 1))
        case .closeBox:
            // Platinum close box: small square, beveled inside a dark line.
            ZStack {
                p.face
                Rectangle().strokeBorder(p.dark ?? p.shadow, lineWidth: 1)
                Rectangle().fill(LinearGradient(colors: [p.light, p.shadow], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(2)
            }
            .frame(width: 12, height: 12)
            .padding(.horizontal, 3)
            .background(p.face)
        case .signal:
            HStack(alignment: .bottom, spacing: 1) {
                ForEach(0..<4, id: \.self) { i in
                    Rectangle().fill(p.titleText).frame(width: 2, height: CGFloat(4 + i * 3))
                }
            }
            .frame(height: 14, alignment: .bottom)
        case .leds:
            HStack(alignment: .top, spacing: 3) {
                Circle().fill(Color(red: 0.25, green: 0.65, blue: 1.0))
                    .overlay(Circle().fill(.white.opacity(0.7)).frame(width: 4, height: 4).offset(x: -2, y: -2))
                    .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                    .frame(width: 16, height: 16)
                ForEach([Color(red: 0.95, green: 0.2, blue: 0.2), Color(red: 1, green: 0.85, blue: 0.2), Color(red: 0.3, green: 0.85, blue: 0.3)], id: \.self) { c in
                    Circle().fill(c).overlay(Circle().strokeBorder(.black.opacity(0.5), lineWidth: 1)).frame(width: 6, height: 6)
                }
            }
        case .solar:
            HStack(spacing: 1) {
                ForEach(0..<4, id: \.self) { _ in
                    Rectangle().fill(Color(red: 0.24, green: 0.16, blue: 0.12))
                        .overlay(Rectangle().fill(Color(red: 0.36, green: 0.26, blue: 0.2)).frame(width: 1))
                        .frame(width: 9, height: 12)
                }
            }
            .padding(1)
            .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        case .teletext:
            PixelText("P100", color: .white)
        case .abxy:
            ZStack {
                Circle().fill(Color(red: 0.55, green: 0.5, blue: 0.85)).frame(width: 5, height: 5).offset(y: -4)
                Circle().fill(Color(red: 0.35, green: 0.7, blue: 0.4)).frame(width: 5, height: 5).offset(x: -4)
                Circle().fill(Color(red: 0.95, green: 0.8, blue: 0.3)).frame(width: 5, height: 5).offset(y: 4)
                Circle().fill(Color(red: 0.85, green: 0.3, blue: 0.3)).frame(width: 5, height: 5).offset(x: 4)
            }
            .frame(width: 14, height: 14)
        }
    }
}

// MARK: - Band under the title bar

struct BandView: View {
    let band: Band
    var theme = Theme.current

    static let blockColors: [(Color, Color, Color)] = [
        (Color(red: 0.0, green: 0.8, blue: 0.9), Color(red: 0.6, green: 1, blue: 1), Color(red: 0, green: 0.45, blue: 0.55)),
        (Color(red: 0.95, green: 0.8, blue: 0.1), Color(red: 1, green: 0.95, blue: 0.6), Color(red: 0.6, green: 0.45, blue: 0)),
        (Color(red: 0.65, green: 0.25, blue: 0.85), Color(red: 0.85, green: 0.6, blue: 1), Color(red: 0.38, green: 0.1, blue: 0.5)),
        (Color(red: 0.2, green: 0.8, blue: 0.3), Color(red: 0.6, green: 1, blue: 0.6), Color(red: 0.05, green: 0.45, blue: 0.1)),
        (Color(red: 0.9, green: 0.2, blue: 0.2), Color(red: 1, green: 0.6, blue: 0.6), Color(red: 0.5, green: 0.05, blue: 0.05)),
        (Color(red: 0.2, green: 0.35, blue: 0.95), Color(red: 0.6, green: 0.7, blue: 1), Color(red: 0.05, green: 0.12, blue: 0.5)),
        (Color(red: 0.95, green: 0.55, blue: 0.1), Color(red: 1, green: 0.8, blue: 0.5), Color(red: 0.55, green: 0.28, blue: 0)),
    ]

    var body: some View {
        switch band {
        case .none:
            EmptyView()
        case .blocks:
            // A row of beveled falling blocks, colors in tetromino runs.
            Canvas { ctx, size in
                let s: CGFloat = 8
                var i = 0, x: CGFloat = 0
                while x < size.width {
                    let (m, l, d) = BandView.blockColors[(i / 2) % BandView.blockColors.count]
                    ctx.fill(Path(CGRect(x: x, y: 0, width: s, height: s)), with: .color(d))
                    ctx.fill(Path(CGRect(x: x, y: 0, width: s - 1, height: s - 1)), with: .color(l))
                    ctx.fill(Path(CGRect(x: x + 1, y: 1, width: s - 2, height: s - 2)), with: .color(m))
                    x += s; i += 1
                }
            }
            .frame(height: 8)
        case .stripes(let colors):
            VStack(spacing: 0) {
                ForEach(Array(colors.enumerated()), id: \.offset) { _, c in c.frame(height: 2) }
            }
        case .mosaic:
            // Teletext-style 2x3 mosaic cells in the seven teletext colors, fixed pattern.
            Canvas { ctx, size in
                let colors: [Color] = [.red, .green, .yellow, .blue, Color(red: 1, green: 0, blue: 1), .cyan, .white]
                let cw: CGFloat = 4, ch: CGFloat = 3
                var col = 0, x: CGFloat = 0
                while x < size.width {
                    for row in 0..<2 where (col * 7 + row * 3) % 5 != 0 {
                        ctx.fill(Path(CGRect(x: x, y: CGFloat(row) * ch, width: cw, height: ch)),
                                 with: .color(colors[(col / 3) % colors.count]))
                    }
                    x += cw; col += 1
                }
            }
            .frame(height: 6)
        case .road:
            // Asphalt strip with a dashed yellow center line.
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.24, green: 0.24, blue: 0.25)))
                var x: CGFloat = 2
                while x < size.width {
                    ctx.fill(Path(CGRect(x: x, y: size.height / 2 - 1, width: 8, height: 2)), with: .color(Color(red: 1, green: 0.82, blue: 0.1)))
                    x += 14
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Backdrop

struct BackdropView: View {
    var theme = Theme.current

    var body: some View {
        let p = Theme.palette
        ZStack {
            p.face
            switch p.backdrop {
            case .none:
                EmptyView()
            case .scanlines:
                Canvas { ctx, size in
                    var y: CGFloat = 0
                    while y < size.height { ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(p.pattern)); y += 3 }
                }
            case .dotGrid:
                Canvas { ctx, size in
                    var y: CGFloat = 2
                    while y < size.height { ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 0.5)), with: .color(p.pattern)); y += 3 }
                    var x: CGFloat = 2
                    while x < size.width { ctx.fill(Path(CGRect(x: x, y: 0, width: 0.5, height: size.height)), with: .color(p.pattern)); x += 3 }
                }
            case .sparkles:
                LinearGradient(colors: [p.face, p.gradientEnd ?? p.face], startPoint: .top, endPoint: .bottom)
                Canvas { ctx, size in
                    let spots: [(CGFloat, CGFloat, CGFloat)] = [(0.08, 0.2, 3), (0.93, 0.12, 4), (0.55, 0.06, 2), (0.82, 0.55, 3),
                                                                (0.12, 0.78, 2), (0.66, 0.92, 3), (0.35, 0.45, 2)]
                    for (fx, fy, r) in spots {
                        let c = CGPoint(x: fx * size.width, y: fy * size.height)
                        var star = Path()
                        star.move(to: .init(x: c.x, y: c.y - r * 2)); star.addLine(to: .init(x: c.x + r * 0.4, y: c.y - r * 0.4))
                        star.addLine(to: .init(x: c.x + r * 2, y: c.y)); star.addLine(to: .init(x: c.x + r * 0.4, y: c.y + r * 0.4))
                        star.addLine(to: .init(x: c.x, y: c.y + r * 2)); star.addLine(to: .init(x: c.x - r * 0.4, y: c.y + r * 0.4))
                        star.addLine(to: .init(x: c.x - r * 2, y: c.y)); star.addLine(to: .init(x: c.x - r * 0.4, y: c.y - r * 0.4))
                        star.closeSubpath()
                        ctx.fill(star, with: .color(p.pattern))
                    }
                }
            case .pitch:
                // Mown grass: wide alternating vertical stripes.
                Canvas { ctx, size in
                    var x: CGFloat = 0
                    while x < size.width { ctx.fill(Path(CGRect(x: x, y: 0, width: 20, height: size.height)), with: .color(p.pattern)); x += 40 }
                }
            }
        }
    }
}

/// Mac-style title pinstripes: thin horizontal lines.
struct Pinstripes: View {
    let color: Color
    var body: some View {
        Canvas { ctx, size in
            var y: CGFloat = 4
            while y < size.height - 3 { ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(color)); y += 2 }
        }
    }
}
