import AppKit
import SwiftUI
import SideQuestCore

struct PanelActions {
    var drag: (NSEvent) -> Void
    var hide: () -> Void
}

struct RootView: View {
    @ObservedObject var model: AppModel
    let actions: PanelActions

    private var compact: Bool { model.board.settings.mode == .compact && !model.editing }

    var body: some View {
        VStack(spacing: 0) {
            TitleBar(model: model, actions: actions)
            Group {
                if model.editing { EditView(model: model) }
                else if compact { CompactView(model: model) }
                else { CardsView(model: model) }
            }
            .padding(6)
            StatusStrip(model: model)
        }
        .frame(width: compact ? 280 : 320)
        .fixedSize(horizontal: false, vertical: true)
        .background(Theme.face)
        .bevel()
        .overlay(Rectangle().stroke(Theme.ink.opacity(0.7), lineWidth: 1))
        .onExitCommand {
            model.editing = false
            NotificationCenter.default.post(name: .sq95EndTyping, object: nil)
        }
        .background(focusShortcuts)
    }

    /// ⌘1–⌘3 jump focus between quests (work while the panel has keyboard focus).
    private var focusShortcuts: some View {
        ZStack {
            ForEach(Array(model.board.quests.prefix(3).enumerated()), id: \.element.id) { i, q in
                Button("") { model.board.focus(q.id) }
                    .keyboardShortcut(KeyEquivalent(Character("\(i + 1)")), modifiers: .command)
            }
        }
        .opacity(0).accessibilityHidden(true)
    }
}

// MARK: - Title bar

struct TitleBar: View {
    @ObservedObject var model: AppModel
    let actions: PanelActions

    var body: some View {
        let s = model.board.settings
        HStack(spacing: 3) {
            DragHandle(onDrag: actions.drag, onDoubleClick: toggleMode)
                .overlay(alignment: .leading) {
                    HStack(spacing: 5) {
                        PixelIcon(art: Theme.palette.logo, scale: 1.5)
                        Text(Theme.palette.title).font(Theme.titleFont).foregroundStyle(Theme.palette.titleText)
                    }
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
                }
                .accessibilityLabel("Checkpoint title bar. Drag to move.")

            Button { model.board.settings.alwaysOnTop.toggle() } label: {
                Image(systemName: s.alwaysOnTop ? "pin.fill" : "pin.slash").font(.system(size: 8, weight: .bold))
            }
            .buttonStyle(ChromeButtonStyle(active: s.alwaysOnTop))
            .help(s.alwaysOnTop ? "Always on top: on" : "Always on top: off")
            .accessibilityLabel(s.alwaysOnTop ? "Always on top, on" : "Always on top, off")

            Button { model.board.settings.positionLocked.toggle() } label: {
                Image(systemName: s.positionLocked ? "lock.fill" : "lock.open").font(.system(size: 8, weight: .bold))
            }
            .buttonStyle(ChromeButtonStyle(active: s.positionLocked))
            .help(s.positionLocked ? "Position locked" : "Position unlocked")
            .accessibilityLabel(s.positionLocked ? "Position locked" : "Position unlocked")

            Button { model.editing.toggle() } label: {
                Image(systemName: "pencil").font(.system(size: 8, weight: .bold))
            }
            .buttonStyle(ChromeButtonStyle(active: model.editing))
            .keyboardShortcut("e", modifiers: .command)
            .help("Edit quests (⌘E)")
            .accessibilityLabel("Edit quests")

            Button(action: toggleMode) { Text(s.mode == .compact ? "□" : "_") }
                .buttonStyle(ChromeButtonStyle())
                .keyboardShortcut(".", modifiers: .command)
                .help(s.mode == .compact ? "Show all quests (⌘.)" : "Compact (⌘.)")
                .accessibilityLabel(s.mode == .compact ? "Show all quests" : "Compact mode")

            Button(action: actions.hide) { Text("×") }
                .buttonStyle(ChromeButtonStyle())
                .keyboardShortcut("w", modifiers: .command)
                .help("Hide (bring back from the menu bar)")
                .accessibilityLabel("Hide panel")
        }
        .padding(3)
        .frame(height: 22)
        .background(Theme.titleBar)
    }

    private func toggleMode() {
        model.board.settings.mode = model.board.settings.mode == .compact ? .cards : .compact
    }
}

/// AppKit view that starts a native window drag (works with a borderless panel).
struct DragHandle: NSViewRepresentable {
    var onDrag: (NSEvent) -> Void
    var onDoubleClick: () -> Void

    final class HandleView: NSView {
        var onDrag: ((NSEvent) -> Void)?
        var onDoubleClick: (() -> Void)?
        override func mouseDown(with event: NSEvent) {
            if event.clickCount == 2 { onDoubleClick?() } else { onDrag?(event) }
        }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    }

    func makeNSView(context: Context) -> HandleView { HandleView() }
    func updateNSView(_ v: HandleView, context: Context) {
        v.onDrag = onDrag
        v.onDoubleClick = onDoubleClick
    }
}

// MARK: - Cards (normal mode)

struct CardsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 5) {
            if model.board.quests.isEmpty {
                EmptyState(model: model)
            } else {
                ForEach(model.board.quests) { q in QuestCard(model: model, quest: q) }
            }
        }
    }
}

struct QuestCard: View {
    @ObservedObject var model: AppModel
    let quest: Quest
    private var focused: Bool { model.board.focusedID == quest.id }

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            Button { model.board.focus(quest.id) } label: {
                PixelIcon(art: focused ? Theme.palette.focusMark : Theme.palette.idleMark, scale: 1.4)
                    .frame(width: 14, height: 16)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(focused ? "\(quest.title), current focus" : "Focus on \(quest.title)")

            VStack(alignment: .leading, spacing: 3) {
                Text(quest.title)
                    .font(Theme.questFont)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .direction(for: quest.title)
                HStack(spacing: 4) {
                    Text(TextDirection.isRTL(quest.subgoal.isEmpty ? quest.title : quest.subgoal) ? "↲" : "↳")
                        .font(Theme.bodyFont).foregroundStyle(Theme.purple)
                    CommitField(placeholder: "Next tiny step…", value: quest.subgoal, font: Theme.bodyFont,
                                directionHint: quest.title) {
                        model.board.setSubgoal(quest.id, $0)
                    }
                }
                .direction(for: quest.subgoal.isEmpty ? quest.title : quest.subgoal)
            }

            Button { model.finish(quest.id) } label: { Text("✓") }
                .buttonStyle(ChromeButtonStyle())
                .help("Quest complete")
                .accessibilityLabel("Finish \(quest.title)")
        }
        .padding(6)
        .background(focused ? Theme.card : Theme.face)
        .bevel(sunken: focused)
        .overlay(alignment: .leading) {
            if focused { Rectangle().fill(Theme.teal).frame(width: 3) }
        }
        .contentShape(Rectangle())
        .onTapGesture { model.board.focus(quest.id) }
    }
}

struct EmptyState: View {
    @ObservedObject var model: AppModel
    var body: some View {
        VStack(spacing: 6) {
            Text("No quests loaded.").font(Theme.questFont).foregroundStyle(Theme.ink)
            Text("Insert disk 1 of 3.").font(Theme.chromeFont).foregroundStyle(Theme.muted)
            Button("New quest") { model.editing = true }
                .buttonStyle(ChromeButtonStyle())
                .keyboardShortcut("n", modifiers: .command)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}

// MARK: - Compact

struct CompactView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        if let q = model.board.focused {
            HStack(spacing: 6) {
                PixelIcon(art: Theme.palette.focusMark, scale: 1.4)
                VStack(alignment: .leading, spacing: 1) {
                    Text(q.title).font(Theme.questFont).foregroundStyle(Theme.ink).lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .direction(for: q.title)
                    Text((TextDirection.isRTL(q.subgoal.isEmpty ? q.title : q.subgoal) ? "↲ " : "↳ ") + (q.subgoal.isEmpty ? "…" : q.subgoal))
                        .font(Theme.bodyFont).foregroundStyle(Theme.muted).lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .direction(for: q.subgoal.isEmpty ? q.title : q.subgoal)
                }
                if model.board.quests.count > 1 {
                    Button(action: next) { Text("⇅") }
                        .buttonStyle(ChromeButtonStyle())
                        .help("Next quest")
                        .accessibilityLabel("Switch to next quest")
                }
                Button { model.finish(q.id) } label: { Text("✓") }
                    .buttonStyle(ChromeButtonStyle())
                    .accessibilityLabel("Finish \(q.title)")
            }
        } else {
            EmptyState(model: model)
        }
    }

    private func next() {
        let qs = model.board.quests
        guard let i = qs.firstIndex(where: { $0.id == model.board.focusedID }) else { return }
        model.board.focus(qs[(i + 1) % qs.count].id)
    }
}

// MARK: - Edit mode

struct EditView: View {
    @ObservedObject var model: AppModel
    @State private var newTitle = ""

    var body: some View {
        VStack(spacing: 5) {
            ForEach(Array(model.board.quests.enumerated()), id: \.element.id) { i, q in
                HStack(spacing: 4) {
                    VStack(spacing: 3) {
                        CommitField(placeholder: "Quest", value: q.title, font: Theme.questFont, allowEmpty: false) {
                            model.board.rename(q.id, to: $0)
                        }
                        CommitField(placeholder: "Current sub-goal", value: q.subgoal, font: Theme.bodyFont,
                                    directionHint: q.title) {
                            model.board.setSubgoal(q.id, $0)
                        }
                    }
                    .padding(4).background(Theme.card).bevel(sunken: true)
                    VStack(spacing: 2) {
                        Button { model.board.move(q.id, by: -1) } label: { Text("▲") }
                            .buttonStyle(ChromeButtonStyle()).disabled(i == 0)
                            .accessibilityLabel("Move \(q.title) up")
                        Button { model.board.move(q.id, by: 1) } label: { Text("▼") }
                            .buttonStyle(ChromeButtonStyle()).disabled(i == model.board.quests.count - 1)
                            .accessibilityLabel("Move \(q.title) down")
                    }
                    Button { model.board.remove(q.id) } label: { Text("✕") }
                        .buttonStyle(ChromeButtonStyle())
                        .help("Drop quest (no XP)")
                        .accessibilityLabel("Delete \(q.title)")
                }
            }
            if model.board.canAdd {
                HStack(spacing: 4) {
                    NewQuestField(text: $newTitle, onSubmit: add)
                        .padding(4).background(Theme.card).bevel(sunken: true)
                    Button("Add", action: add).buttonStyle(ChromeButtonStyle())
                        .disabled(Board.clean(newTitle).isEmpty)
                }
            } else {
                Text("3/3 slots full. Finish one to start another.")
                    .font(Theme.chromeFont).foregroundStyle(Theme.muted)
            }
            HStack {
                ThemePicker(model: model)
                Spacer()
                Button("Done") {
                    model.editing = false
                    NotificationCenter.default.post(name: .sq95EndTyping, object: nil)
                }
                    .buttonStyle(ChromeButtonStyle())
                    .keyboardShortcut(.return, modifiers: .command)
            }
        }
    }

    private func add() {
        if model.board.add(title: newTitle) != nil { newTitle = "" }
    }
}

/// "New quest" input. Like CommitField, its alignment only follows the text when not typing,
/// because changing alignment mid-edit ends the edit after one character.
struct NewQuestField: View {
    @Binding var text: String
    let onSubmit: () -> Void
    @FocusState private var focused: Bool
    @State private var typingRTL: Bool?

    var body: some View {
        let rtl = (TypingFix.freezeAlignment ? typingRTL : nil) ?? TextDirection.isRTL(text)
        TextField("", text: $text)
            .textFieldStyle(.plain).font(Theme.questFont).foregroundStyle(Theme.ink)
            .multilineTextAlignment(rtl ? .trailing : .leading)
            .environment(\.layoutDirection, .leftToRight)
            .background(alignment: .leading) {
                if text.isEmpty {
                    Text("New quest… (Enter)").font(Theme.questFont).foregroundStyle(Theme.muted)
                        .allowsHitTesting(false)
                }
            }
            .accessibilityLabel("New quest")
            .focused($focused)
            .onChange(of: focused) { _, f in typingRTL = f ? TextDirection.isRTL(text) : nil }
            .onChange(of: text) { _, t in
                if t.count > Board.maxTitleLength { text = String(t.prefix(Board.maxTitleLength)) }
            }
            .onSubmit(onSubmit)
    }
}

/// Text field that saves as you type but keeps its own text, so clearing a title to retype it
/// doesn't snap back to the old value. Syncs from the model when not being edited.
struct CommitField: View {
    let placeholder: String
    let value: String
    var font: Font = Theme.bodyFont
    var allowEmpty = true
    /// Used to pick alignment while the field is empty (e.g. the quest title for its sub-goal).
    var directionHint: String? = nil
    let commit: (String) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool
    /// Alignment is frozen while typing. Changing a live NSTextField's alignment ends its editing
    /// session, which is why only one character got through when it flipped Hebrew <-> English.
    @State private var typingRTL: Bool?

    private var naturalRTL: Bool { TextDirection.isRTL(text.isEmpty ? (directionHint ?? "") : text) }

    var body: some View {
        let rtl = (TypingFix.freezeAlignment ? typingRTL : nil) ?? naturalRTL
        // macOS ignores placeholder colors on plain fields, so draw a readable one ourselves.
        TextField("", text: $text)
            .textFieldStyle(.plain)
            .font(font)
            .foregroundStyle(Theme.ink)
            // Align by the text itself (or the hint) so Hebrew sits right and English left.
            .multilineTextAlignment(rtl ? .trailing : .leading)
            .environment(\.layoutDirection, .leftToRight)
            .background(alignment: rtl ? .trailing : .leading) {
                if text.isEmpty {
                    Text(placeholder).font(font).foregroundStyle(Theme.muted).allowsHitTesting(false)
                }
            }
            .accessibilityLabel(placeholder)
            .focused($focused)
            .onAppear { text = value }
            .onChange(of: value) { _, v in if !focused { text = v } }
            .onChange(of: text) { _, t in
                if t.count > Board.maxTitleLength { text = String(t.prefix(Board.maxTitleLength)); return }
                if allowEmpty || !Board.clean(t).isEmpty { commit(t) }
            }
            .onSubmit {
                focused = false
                NotificationCenter.default.post(name: .sq95EndTyping, object: nil)
            }
            .onChange(of: focused) { _, f in
                typingRTL = f ? naturalRTL : nil
                if !f { text = value }
            }
    }
}

// MARK: - Theme picker

/// Four mini previews (title bar + logo on the window face). Click to switch; saved right away.
/// The chosen theme's name is spelled out next to them.
struct ThemePicker: View {
    @ObservedObject var model: AppModel

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ThemeID.allCases, id: \.self) { id in
                let p = Palette.of(id)
                let on = model.board.settings.theme == id
                Button { model.board.settings.theme = id } label: {
                    VStack(spacing: 0) {
                        LinearGradient(colors: p.titleBar.count > 1 ? p.titleBar : [p.titleBar[0], p.titleBar[0]],
                                       startPoint: .leading, endPoint: .trailing).frame(height: 5)
                        ZStack { p.face; PixelIcon(art: p.logo, scale: 1) }.frame(height: 13)
                    }
                    .frame(width: 24)
                    .overlay(Rectangle().stroke(on ? Theme.ink : Theme.shadow, lineWidth: on ? 2 : 1))
                }
                .buttonStyle(.plain)
                .help(id.displayName)
                .accessibilityLabel("Theme \(id.displayName)\(on ? ", selected" : "")")
            }
            Text(model.board.settings.theme.displayName)
                .font(Theme.chromeFont).foregroundStyle(Theme.muted).lineLimit(1)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Status strip

struct StatusStrip: View {
    @ObservedObject var model: AppModel

    var body: some View {
        HStack(spacing: 4) {
            if let n = model.notice {
                Text(n).lineLimit(2)
                Spacer(minLength: 0)
                Button("OK") { model.notice = nil }.buttonStyle(ChromeButtonStyle())
            } else if let s = model.status {
                Text(s).lineLimit(1)
                Spacer(minLength: 0)
            } else {
                ThemedStatus(board: model.board)
            }
        }
        .font(Theme.chromeFont)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 5).padding(.vertical, 2)
        .bevel(sunken: true)
        .padding([.horizontal, .bottom], 4)
        .accessibilityElement(children: .combine)
    }
}

/// The bottom strip in each theme's own language. Same two numbers everywhere: quests finished
/// (as XP) and open quests out of 3.
struct ThemedStatus: View {
    let board: Board
    private var xp: Int { board.completedCount * 100 }
    private var open: Int { board.quests.count }

    var body: some View {
        let p = Theme.palette
        switch p.status {
        case .minesweeper:
            // Quests finished, face, open quests. Board cleared after a win: shades on.
            LEDCounter(value: board.completedCount).accessibilityLabel("\(board.completedCount) quests finished")
            Spacer(minLength: 0)
            PixelIcon(art: open == 0 && board.completedCount > 0 ? .cool : .smiley, scale: 1.2)
                .frame(width: 18, height: 17).background(Theme.face).bevel()
            Spacer(minLength: 0)
            LEDCounter(value: open).accessibilityLabel("\(open) of \(Board.maxQuests) quests")
        case .resources:
            PixelIcon(art: .coin, scale: 1.5)
            Text("\(xp)").accessibilityLabel("\(xp) XP")
            Spacer(minLength: 0)
            PixelIcon(art: .villager, scale: 1.5)
            Text("\(open)/\(Board.maxQuests)").accessibilityLabel("\(open) of \(Board.maxQuests) quests")
        case .hud:
            PixelIcon(art: .medkit, scale: 1.5)
            Text("\(xp) XP").foregroundStyle(p.accent)
            Spacer(minLength: 0)
            Text("OBJ \(open)/\(Board.maxQuests)").foregroundStyle(p.accent)
                .accessibilityLabel("\(open) of \(Board.maxQuests) quests")
        case .lcd:
            HStack(spacing: 6) {
                Text("TRK \(String(format: "%02d/%02d", open, Board.maxQuests))")
                    .accessibilityLabel("\(open) of \(Board.maxQuests) quests")
                Spacer(minLength: 0)
                PixelIcon(art: .equalizer, scale: 1.2)
                Text(String(format: "XP %04d", min(xp, 9999))).accessibilityLabel("\(xp) XP")
            }
            .font(.system(size: 11, weight: .bold, design: .monospaced))
            .foregroundStyle(p.lcdText)
            .padding(.horizontal, 4).padding(.vertical, 1)
            .background(p.lcdBack)
        }
    }
}
