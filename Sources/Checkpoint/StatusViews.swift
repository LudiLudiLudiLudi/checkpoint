import SwiftUI
import CheckpointCore

/// The bottom strip in each theme's own language. Same numbers everywhere: quests finished
/// (as XP / score / counter), open quests out of 5, and progress to the next level (5 quests a level).
struct ThemedStatus: View {
    let board: Board
    var theme = Theme.current
    private var xp: Int { board.xp }
    private var done: Int { board.completedCount }
    private var open: Int { board.quests.count }
    private var max: Int { Board.maxQuests }
    private var progress: Double { board.levelProgress }
    private var lit: Int { done % Board.questsPerLevel }

    var body: some View {
        let p = Theme.palette
        switch p.status {
        // MARK: 0.2.0 strips (unchanged)
        case .minesweeper:
            // Quests finished, face, open quests. Board cleared after a win: shades on.
            LEDCounter(value: done).accessibilityLabel("\(done) quests finished")
            Spacer(minLength: 0)
            PixelIcon(art: open == 0 && done > 0 ? .cool : .smiley, scale: 1.2)
                .frame(width: 18, height: 17).background(Theme.face).bevel()
            Spacer(minLength: 0)
            LEDCounter(value: open).accessibilityLabel("\(open) of \(max) quests")
        case .resources:
            PixelIcon(art: .coin, scale: 1.5)
            Text("\(xp)").accessibilityLabel("\(xp) XP")
            Spacer(minLength: 0)
            PixelIcon(art: .villager, scale: 1.5)
            Text("\(open)/\(max)").accessibilityLabel("\(open) of \(max) quests")
        case .hud:
            PixelIcon(art: .medkit, scale: 1.5)
            Text("\(xp) XP").foregroundStyle(p.accent)
            Spacer(minLength: 0)
            Text("OBJ \(open)/\(max)").foregroundStyle(p.accent)
                .accessibilityLabel("\(open) of \(max) quests")
        case .lcd:
            HStack(spacing: 6) {
                Text("TRK \(String(format: "%02d/%02d", open, max))")
                    .accessibilityLabel("\(open) of \(max) quests")
                Spacer(minLength: 0)
                PixelIcon(art: .equalizer, scale: 1.2)
                Text(String(format: "XP %04d", min(xp, 9999))).accessibilityLabel("\(xp) XP")
            }
            .font(.system(size: 11, weight: .bold, design: .monospaced))
            .foregroundStyle(p.lcdText)
            .padding(.horizontal, 4).padding(.vertical, 1)
            .background(p.lcdBack)

        // MARK: Desktop
        case .segmentBar:
            Text("\(xp) XP")
            LevelBar(fraction: progress, segments: 10, fill: p.accent, trough: .white, border: .black, height: 12)
            Text("Lv \(board.level)  \(open)/\(max)")
        case .platinumBar:
            Text("Level \(board.level)")
            LevelBar(fraction: progress, fill: Color(red: 0.4, green: 0.4, blue: 0.88), trough: .white, border: p.shadow,
                     radius: 4, height: 11, stripes: .white.opacity(0.35))
            Text("\(open)/\(max)")
        case .basic:
            PixelText("READY.", color: p.ink)
            Rectangle().fill(p.ink).frame(width: 10, height: 14)
            Spacer(minLength: 0)
            PixelText("\(xp) XP FREE", color: p.ink)
        case .fkeys:
            HStack(spacing: 3) {
                fkey("1", "XP \(xp)")
                fkey("2", "Open \(open)/\(max)")
                fkey("3", "Lv \(board.level)")
                Spacer(minLength: 0)
            }
            .font(.system(size: 11, weight: .bold, design: .monospaced))

        // MARK: Consoles & arcade
        case .hpBar:
            PixelText("HP", color: p.ink)
            LevelBar(fraction: progress, segments: 10, fill: p.ink, trough: p.face, border: p.ink, radius: 2, height: 11)
            PixelText("LV\(board.level)", color: p.ink)
        case .hearts:
            HStack(spacing: 2) {
                ForEach(0..<Board.questsPerLevel, id: \.self) { i in
                    PixelIcon(art: i < lit ? .heart(Color(red: 0.9, green: 0.15, blue: 0.15)) : .heartEmpty(.white), scale: 1.5)
                }
            }
            .accessibilityElement().accessibilityLabel("\(lit) of \(Board.questsPerLevel) hearts")
            Spacer(minLength: 0)
            PixelText(String(format: "%06d", Swift.min(xp, 999_999)), color: .white)
        case .arcade:
            PixelText("1UP", color: Color(red: 1, green: 0.2, blue: 0.2))
            PixelText(String(format: "%06d", Swift.min(xp, 999_999)), color: .white)
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                ForEach(0..<open, id: \.self) { _ in PixelIcon(art: .powerPellet(Color(red: 1, green: 0.72, blue: 0.6)), scale: 1.4) }
            }
            .accessibilityElement().accessibilityLabel("\(open) of \(max) quests")
        case .tetris:
            PixelText("LINES", color: .white)
            PixelText(String(format: "%03d", Swift.min(done, 999)), color: p.accent)
            Spacer(minLength: 0)
            PixelText("LEVEL", color: .white)
            PixelText(String(format: "%02d", Swift.min(board.level, 99)), color: p.accent2)
        case .sega:
            HStack(spacing: 6) {
                segaPair("SCORE", "\(xp)")
                segaPair("TIME", String(format: "0:%02d", done % 60))
                segaPair("QUESTS", "\(open)")
            }
            .font(.system(size: 11, weight: .black).italic())
            Spacer(minLength: 0)
        case .rpg:
            Text("HP").font(.system(size: 11, weight: .heavy)).foregroundStyle(p.accent)
            LevelBar(fraction: progress, fill: Color(red: 0.4, green: 0.85, blue: 0.45), trough: Color(red: 0.06, green: 0.1, blue: 0.3),
                     border: .white, radius: 3, height: 9)
            Text("LV \(board.level)").font(.system(size: 11, weight: .heavy)).foregroundStyle(.white)

        // MARK: Gadgets
        case .tape:
            PixelIcon(art: .reel(Color(red: 0.75, green: 0.75, blue: 0.75)), scale: 1.6)
            SevenSeg(text: String(format: "%03d", Swift.min(done, 999)), color: .white, digitWidth: 7, height: 12)
                .padding(.horizontal, 4).padding(.vertical, 2).background(.black)
                .overlay(Rectangle().strokeBorder(Color(white: 0.5), lineWidth: 1))
            PixelIcon(art: .reel(Color(red: 0.75, green: 0.75, blue: 0.75)), scale: 1.6)
            Spacer(minLength: 0)
            Text("AUTO REVERSE").font(.system(size: 9, weight: .heavy).italic()).foregroundStyle(p.accent)
            Text("\(open)/\(max)")
        case .nokia:
            battery
            Spacer(minLength: 0)
            Text("Menu").font(.system(size: 13, weight: .bold)).foregroundStyle(p.ink)
            Spacer(minLength: 0)
            PixelText("\(xp)", color: p.ink)
        case .calc:
            VStack(alignment: .leading, spacing: 1) {
                Text("M").font(.system(size: 8, weight: .bold))
                Text("LV\(board.level)").font(.system(size: 8, weight: .bold))
            }
            .foregroundStyle(p.ink)
            Spacer(minLength: 0)
            SevenSeg(text: String(format: "%8d.", xp), color: p.ink, ghost: p.ink.opacity(0.08), digitWidth: 9, height: 16, thickness: 2)
        case .pet:
            HStack(spacing: 2) {
                ForEach(0..<4, id: \.self) { i in
                    PixelIcon(art: i < lit ? .heart(p.ink) : .heartEmpty(p.ink), scale: 1.4)
                }
            }
            .accessibilityElement().accessibilityLabel("\(lit) of 4 hearts")
            Spacer(minLength: 0)
            PixelText("AGE \(done)", color: p.ink)
        case .dex:
            PixelText(String(format: "NO.%03d", Swift.min(done, 999)), color: p.ink)
            Spacer(minLength: 0)
            PixelText("OPEN \(open)/\(max)", color: p.ink)

        // MARK: Screens & net
        case .vhs:
            PixelText("SP", color: .white)
            LevelBar(fraction: progress, segments: 8, fill: .white, trough: .clear, border: .white.opacity(0.7), height: 10)
            PixelText(String(format: "%d:%02d:00", done / 60, done % 60), color: .white)
        case .fastext:
            HStack(spacing: 2) {
                fastKey(.red, "XP \(xp)", ink: .white)
                fastKey(.green, "\(open)/\(max)", ink: .black)
                fastKey(.yellow, "LV\(board.level)", ink: .black)
                fastKey(.cyan, "P100", ink: .black)
            }
            .font(.system(size: 10, weight: .heavy, design: .monospaced))
        case .messenger:
            Circle().fill(Color(red: 0.2, green: 0.75, blue: 0.2)).frame(width: 8, height: 8)
                .overlay(Circle().strokeBorder(.white, lineWidth: 1))
            Text("Online")
            Spacer(minLength: 0)
            Text("\(done) done · \(open)/\(max) open").foregroundStyle(p.muted)
        case .amp:
            SevenSeg(text: String(format: "%02d:%02d", Swift.min(done, 99), 0), color: Color(red: 0, green: 0.9, blue: 0), digitWidth: 7, height: 12)
            VStack(alignment: .leading, spacing: 2) {
                PixelText("128 KBPS 44 KHZ", color: Color(red: 0, green: 0.9, blue: 0), scale: 1)
                LevelBar(fraction: progress, fill: Color(red: 0.75, green: 0.62, blue: 0.2), trough: Color(white: 0.12),
                         border: Color(white: 0.3), radius: 2, height: 6)
            }
        case .loading:
            PixelText("LOADING", color: p.accent2, scale: 1)
            LevelBar(fraction: progress, fill: p.accent, trough: p.face, border: p.accent2, radius: 3, height: 9)
            PixelText("\(Int(progress * 100))%", color: p.accent2, scale: 1)
            Text("skip intro ›").font(.custom("Verdana", size: 9)).underline().foregroundStyle(p.accent2)

        // MARK: Hits
        case .scoreboard:
            // HOME = quests finished, AWAY = quests still open, clock = finished quests as minutes.
            HStack(spacing: 7) {
                PixelText("HOME", color: .white)
                PixelText("\(Swift.min(done, 99))-\(open)", color: p.accent)
                    .accessibilityLabel("\(done) finished, \(open) open")
                PixelText("AWAY", color: .white)
            }
            Spacer(minLength: 0)
            PixelText(String(format: "%02d'", Swift.min(done * 5, 90)), color: p.accent2)
        case .wanted:
            PixelText("$\(Swift.min(xp, 9_999_999))", color: p.accent2)
            PixelText("X\(board.level)", color: .white).padding(.leading, 6)
            Spacer(minLength: 0)
            HStack(spacing: 2) {
                ForEach(0..<Board.questsPerLevel, id: \.self) { i in
                    PixelIcon(art: .wantedStar(i < lit ? p.accent : Color(white: 0.3)), scale: 1.4)
                }
            }
            .accessibilityElement().accessibilityLabel("Wanted level \(lit) of \(Board.questsPerLevel)")
        case .agi:
            Text("Score:\(xp) of \(xp + open * 100)")
            Spacer(minLength: 0)
            Text("Sound:off")
        case .icq:
            PixelIcon(art: .flower(Color(red: 0.25, green: 0.70, blue: 0.15)), scale: 1.4)
            Text("Online")
            Spacer(minLength: 0)
            Text("\(done) msgs · \(open)/\(max)").foregroundStyle(p.muted)
        }
    }

    private func fkey(_ n: String, _ label: String) -> some View {
        HStack(spacing: 0) {
            Text(n).foregroundStyle(.white).background(.black)
            Text(label).foregroundStyle(.black).padding(.horizontal, 2).background(Color(red: 0, green: 0.67, blue: 0.67))
        }
    }

    private func segaPair(_ label: String, _ value: String) -> some View {
        HStack(spacing: 3) {
            Text(label).foregroundStyle(Color(red: 1, green: 0.85, blue: 0.1))
            Text(value).foregroundStyle(.white)
        }
    }

    private func fastKey(_ c: Color, _ label: String, ink: Color) -> some View {
        Text(label).foregroundStyle(ink).padding(.horizontal, 3).padding(.vertical, 1)
            .frame(maxWidth: .infinity).background(c)
    }

    /// Phone battery: four bars filled by level progress.
    private var battery: some View {
        let ink = Theme.palette.ink
        return HStack(spacing: 1) {
            VStack(spacing: 1) {
                ForEach(0..<4, id: \.self) { i in
                    Rectangle().fill(3 - i < lit ? ink : ink.opacity(0.15)).frame(width: CGFloat(4 + (3 - i) * 2), height: 2)
                }
            }
            .frame(width: 10, alignment: .trailing)
            Rectangle().fill(ink).frame(width: 2, height: 12)
        }
        .accessibilityElement().accessibilityLabel("Level progress \(lit) of \(Board.questsPerLevel)")
    }
}
