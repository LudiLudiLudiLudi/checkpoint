import AppKit
import SideQuestCore

/// `SideQuest95 --typetest`: types into the REAL text fields of the live panel by sending real
/// key-down/key-up NSEvents through NSApp.sendEvent (the same path a keyboard press takes inside
/// the app: window -> field editor -> interpretKeyEvents). Checks what the field shows, not just the model.
@MainActor
final class TypeTest {
    let app: AppDelegate
    var results: [(String, Bool, String)] = []
    init(app: AppDelegate) { self.app = app }
    var pc: PanelController { app.panel }
    var panel: QuestPanel { app.panel.panel }
    var model: AppModel { app.model }

    func check(_ name: String, _ ok: Bool, _ detail: String = "") {
        results.append((name, ok, detail))
        print("\(ok ? "PASS" : "FAIL")  \(name)\(detail.isEmpty ? "" : "  — \(detail)")")
    }

    func fields() -> [NSTextField] {
        var out: [NSTextField] = []
        func walk(_ v: NSView) {
            if let f = v as? NSTextField, f.isEditable { out.append(f) }
            v.subviews.forEach(walk)
        }
        if let c = panel.contentView { walk(c) }
        return out.sorted { $0.convert($0.bounds, to: nil).maxY > $1.convert($1.bounds, to: nil).maxY }
    }

    func key(_ chars: String, code: UInt16 = 0, flags: NSEvent.ModifierFlags = []) {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            guard let e = NSEvent.keyEvent(with: type, location: .zero, modifierFlags: flags,
                                           timestamp: ProcessInfo.processInfo.systemUptime,
                                           windowNumber: panel.windowNumber, context: nil,
                                           characters: chars, charactersIgnoringModifiers: chars,
                                           isARepeat: false, keyCode: code) else { continue }
            NSApp.postEvent(e, atStart: false)   // queued, so it flows through the normal event loop
        }
    }

    /// Types one character per run-loop turn, like a fast typist.
    func type(_ s: String, gap: Double = 0.03, then: @escaping @MainActor () -> Void) {
        var chars = Array(s)
        func next() {
            guard !chars.isEmpty else { return step(0.3, then) }
            key(String(chars.removeFirst()))
            step(gap, next)
        }
        next()
    }

    func shown(_ f: NSTextField) -> String { (f.currentEditor() as? NSTextView)?.string ?? f.stringValue }

    // MARK: keys

    enum Act {
        case type(String)            // one key press per character, a few ms apart
        case burst(String)           // all characters queued at once (very fast typing)
        case key(UInt16, String, NSEvent.ModifierFlags)
        case wait(Double)
        case click(Int)              // click field #n (from the top)
        case run(@MainActor (TypeTest) -> Void)
    }
    static let backspace = Act.key(51, "\u{7f}", [])
    static let fwdDelete = Act.key(117, "\u{F728}", [.function])
    static let left = Act.key(123, "\u{F702}", [.function, .numericPad])
    static let shiftLeft = Act.key(123, "\u{F702}", [.function, .numericPad, .shift])
    static let enter = Act.key(36, "\r", [])
    static let escape = Act.key(53, "\u{1b}", [])
    static let tab = Act.key(48, "\t", [])
    static func cmd(_ c: String, _ code: UInt16) -> Act { .key(code, c, [.command]) }

    struct Scenario {
        let name: String
        var mode: ViewMode = .cards
        var editing = false
        var quests: [(String, String)] = [("Quest A", "")]
        let acts: [Act]
        /// Field to read at the end (index from the top) and the text it must show.
        let field: Int
        let want: String
        /// Model value that must match `want` (nil = don't check, e.g. the new-quest draft).
        var model: (@MainActor (AppModel) -> String)? = { $0.board.quests[0].subgoal }
        var caretAtEnd = true
        var extra: (@MainActor (TypeTest) -> (Bool, String))? = nil
    }

    static let title0: @MainActor (AppModel) -> String = { $0.board.quests[0].title }

    lazy var scenarios: [Scenario] = [
        // 1. Continuous sentences, both languages, mixed, spaces and punctuation, every direction pairing.
        Scenario(name: "cards EN/EN sentence", acts: [.click(0), .type("Hello, world! Step 1-2-3.")], field: 0, want: "Hello, world! Step 1-2-3."),
        Scenario(name: "cards HE quest, EN sub-goal", quests: [("פרק 96", "")], acts: [.click(0), .type("slide 4: pricing")], field: 0, want: "slide 4: pricing"),
        Scenario(name: "cards EN quest, HE sub-goal", quests: [("Deck", "")], acts: [.click(0), .type("לסגור פתיח של 30 שניות.")], field: 0, want: "לסגור פתיח של 30 שניות."),
        Scenario(name: "cards HE/HE sentence", quests: [("פודקאסט", "")], acts: [.click(0), .type("שלום, עולם! מה נשמע?")], field: 0, want: "שלום, עולם! מה נשמע?"),
        Scenario(name: "cards mixed HE+EN", quests: [("Deck", "")], acts: [.click(0), .type("פרק 96: intro + outro, ואז CTA")], field: 0, want: "פרק 96: intro + outro, ואז CTA"),
        Scenario(name: "cards very fast typing (burst)", acts: [.click(0), .burst("the quick brown fox jumps")], field: 0, want: "the quick brown fox jumps"),
        Scenario(name: "cards very fast Hebrew (burst)", acts: [.click(0), .burst("שועל חום קופץ")], field: 0, want: "שועל חום קופץ"),
        // 2. Editing keys.
        Scenario(name: "Backspace", acts: [.click(0), .type("abcd"), TypeTest.backspace, TypeTest.backspace, .type("XY")], field: 0, want: "abXY"),
        Scenario(name: "Backspace over a direction flip", quests: [("Deck", "")], acts: [.click(0), .type("א"), TypeTest.backspace, .type("abc")], field: 0, want: "abc"),
        Scenario(name: "Arrows + insert in the middle", acts: [.click(0), .type("acd"), TypeTest.left, TypeTest.left, .type("b")], field: 0, want: "abcd", caretAtEnd: false),
        Scenario(name: "Forward Delete", acts: [.click(0), .type("abXcd"), TypeTest.left, TypeTest.left, TypeTest.left, TypeTest.fwdDelete], field: 0, want: "abcd", caretAtEnd: false),
        Scenario(name: "Shift+arrows select, then replace", acts: [.click(0), .type("hello world"), TypeTest.shiftLeft, TypeTest.shiftLeft, TypeTest.shiftLeft, TypeTest.shiftLeft, TypeTest.shiftLeft, .type("there")], field: 0, want: "hello there"),
        Scenario(name: "Cmd+A then type replaces all", quests: [("Q", "old text")], acts: [.click(0), TypeTest.cmd("a", 0), .type("new")], field: 0, want: "new"),
        Scenario(name: "Cmd+V paste (EN)", acts: [.run { _ in TypeTest.clip("pasted step") }, .click(0), TypeTest.cmd("v", 9), .type("!")], field: 0, want: "pasted step!"),
        Scenario(name: "Cmd+V paste (HE) then type", quests: [("Deck", "")], acts: [.run { _ in TypeTest.clip("טקסט מודבק") }, .click(0), TypeTest.cmd("v", 9), .type(" ועוד")], field: 0, want: "טקסט מודבק ועוד"),
        Scenario(name: "Cmd+X cut then Cmd+V", acts: [.click(0), .type("ab"), TypeTest.cmd("a", 0), TypeTest.cmd("x", 7), .type("c"), TypeTest.cmd("v", 9)], field: 0, want: "cab"),
        Scenario(name: "Cmd+Z undo last typing", acts: [.click(0), .type("keep"), .wait(0.6), TypeTest.cmd("z", 6)], field: 0, want: "", caretAtEnd: false),
        // 3. Enter / Escape / Tab, leave and come back.
        Scenario(name: "Enter saves and gives keyboard back", acts: [.click(0), .type("done step"), TypeTest.enter, .wait(0.3)], field: 0, want: "done step",
                 caretAtEnd: false, extra: { t in (!t.panel.isKeyWindow && t.saved { $0.quests.first?.subgoal == "done step" }, "key=\(t.panel.isKeyWindow)") }),
        Scenario(name: "Leave (Enter) and re-enter, keep typing", acts: [.click(0), .type("first"), TypeTest.enter, .wait(0.4), .click(0), .wait(0.2), .key(124, "\u{F703}", [.function, .numericPad]), .type(" second")], field: 0, want: "first second"),
        Scenario(name: "Esc in edit mode ends editing", editing: true, acts: [.click(0), .type("Renamed"), TypeTest.escape, .wait(0.4)], field: -1, want: "Quest ARenamed",
                 model: TypeTest.title0, caretAtEnd: false, extra: { t in (!t.model.editing, "editing=\(t.model.editing)") }),
        Scenario(name: "Tab moves title -> sub-goal, typing continues", editing: true, quests: [("T", "")], acts: [.click(0), .type("itle"), TypeTest.tab, .wait(0.2), .type("sub")], field: 1, want: "sub",
                 extra: { t in (t.model.board.quests[0].title == "Title", "title='\(t.model.board.quests[0].title)'") }),
        // 4. Every field in edit mode.
        Scenario(name: "edit: rename title EN", editing: true, quests: [("A", "")], acts: [.click(0), .type("bc def")], field: 0, want: "Abc def", model: TypeTest.title0),
        Scenario(name: "edit: rename title HE", editing: true, quests: [("A", "")], acts: [.click(0), TypeTest.cmd("a", 0), .type("משימה חדשה")], field: 0, want: "משימה חדשה", model: TypeTest.title0),
        Scenario(name: "edit: sub-goal HE", editing: true, quests: [("Deck", "")], acts: [.click(1), .type("תת יעד, עם פסיק.")], field: 1, want: "תת יעד, עם פסיק."),
        Scenario(name: "edit: new quest EN + Enter adds it", editing: true, quests: [], acts: [.click(0), .type("Proposal deck"), TypeTest.enter, .wait(0.3)], field: 2, want: "",
                 model: nil, caretAtEnd: false, extra: { t in (t.model.board.quests.map(\.title) == ["Proposal deck"], "\(t.model.board.quests.map(\.title))") }),
        Scenario(name: "edit: new quest HE + Enter adds it", editing: true, quests: [], acts: [.click(0), .type("פרק חדש לפודקאסט"), TypeTest.enter, .wait(0.3)], field: 2, want: "",
                 model: nil, caretAtEnd: false, extra: { t in (t.model.board.quests.map(\.title) == ["פרק חדש לפודקאסט"], "\(t.model.board.quests.map(\.title))") }),
        // 5. Things that change the window while typing must not end the edit.
        Scenario(name: "pin off/on while typing", acts: [.click(0), .type("ab"), .run { $0.model.board.settings.alwaysOnTop.toggle() }, .wait(0.2), .type("cd"),
                                                         .run { $0.model.board.settings.alwaysOnTop.toggle() }, .wait(0.2), .type("ef")], field: 0, want: "abcdef"),
        Scenario(name: "theme switch while typing", acts: [.click(0), .type("ab"), .run { $0.cycleTheme() }, .wait(0.3), .type("cd"), .run { $0.cycleTheme() }, .wait(0.3), .type("ef")], field: 0, want: "abcdef",
                 extra: { t in let r = t.themeRestore; t.model.board.settings.theme = r; return (true, "") }),
        Scenario(name: "typing in quest 2 of 3 (others untouched)", quests: [("One", "a"), ("Two", ""), ("שלוש", "ג")], acts: [.click(1), .type("second step")], field: 1, want: "second step",
                 model: { $0.board.quests[1].subgoal }, extra: { t in (t.model.board.quests[0].subgoal == "a" && t.model.board.quests[2].subgoal == "ג", "") }),
        Scenario(name: "compact -> cards keeps typed text", acts: [.click(0), .type("kept"), TypeTest.enter, .wait(0.3), .run { $0.model.board.settings.mode = .compact }, .wait(0.4),
                                                                   .run { $0.model.board.settings.mode = .cards }, .wait(0.4)], field: 0, want: "kept", caretAtEnd: false),
        Scenario(name: "80-char cap holds, no crash", acts: [.click(0), .burst(String(repeating: "x", count: 90))], field: 0, want: String(repeating: "x", count: 80)),
    ]

    var themeRestore: ThemeID = .minesweeper
    func cycleTheme() {
        let all = ThemeID.allCases
        let i = all.firstIndex(of: model.board.settings.theme)!
        model.board.settings.theme = all[(i + 1) % all.count]
    }

    static func clip(_ s: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(s, forType: .string)
    }

    func saved(_ ok: (Board) -> Bool) -> Bool {
        model.saveNow()
        let (b, _) = model.store.load()
        return ok(b)
    }

    /// Real click on a field: mouse down/up events at its centre, through the normal event queue.
    func click(_ f: NSTextField) {
        let p = f.convert(NSPoint(x: f.bounds.midX, y: f.bounds.midY), to: nil)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            if let e = NSEvent.mouseEvent(with: type, location: p, modifierFlags: [],
                                          timestamp: ProcessInfo.processInfo.systemUptime,
                                          windowNumber: panel.windowNumber, context: nil,
                                          eventNumber: 0, clickCount: 1, pressure: 1) { NSApp.postEvent(e, atStart: false) }
        }
        // Deliberately NOT making the panel key: these tests may run while someone is typing in
        // another app, and a key panel would take their real keystrokes. Posted events reach the
        // panel by window number instead.
    }

    func perform(_ acts: [Act], then: @escaping @MainActor () -> Void) {
        var rest = acts
        func next() {
            guard !rest.isEmpty else { return step(0.3, then) }
            switch rest.removeFirst() {
            case .type(let s): type(s, then: next)
            case .burst(let s): s.forEach { key(String($0)) }; step(0.5, next)
            case .key(let code, let c, let flags): key(c, code: code, flags: flags); step(0.08, next)
            case .wait(let d): step(d, next)
            case .click(let n):
                let fs = fields()
                if n < fs.count { click(fs[n]) } else { print("INFO  no field #\(n)") }
                step(0.25, next)
            case .run(let f): f(self); step(0.05, next)
            }
        }
        next()
    }

    // MARK: run

    var themes: [ThemeID] = ThemeID.allCases
    var themeIndex = 0

    /// The paste tests use the clipboard; whatever was on it is put back at the end.
    var clipboardBefore: String?

    func run() {
        setvbuf(stdout, nil, _IOLBF, 0)
        clipboardBefore = NSPasteboard.general.string(forType: .string)
        // Someone may be using the Mac while this runs: real clicks pass through the test panel,
        // so it never becomes key and never takes their typing. Posted test events still arrive.
        panel.ignoresMouseEvents = true
        if let only = ProcessInfo.processInfo.environment["SQ95_THEMES"] {
            themes = only.split(separator: ",").compactMap { ThemeID(rawValue: String($0)) }
        }
        pc.show()
        step(0.4) { [self] in runTheme() }
    }

    func runTheme() {
        guard themeIndex < themes.count else { return relaunchSetup() }
        model.board.settings.theme = themes[themeIndex]
        themeRestore = themes[themeIndex]
        print("INFO  theme \(themes[themeIndex].rawValue)")
        runScenario(0)
    }

    func runScenario(_ i: Int) {
        guard i < scenarios.count else { themeIndex += 1; return runTheme() }
        let sc = scenarios[i]
        if let only = ProcessInfo.processInfo.environment["SQ95_ONLY"], !sc.name.contains(only) { return runScenario(i + 1) }
        let label = "[\(themes[themeIndex].rawValue)] \(sc.name)"
        model.editing = false
        NotificationCenter.default.post(name: .sq95EndTyping, object: nil)
        step(0.25) { [self] in
            var b = Board(); b.settings = model.board.settings
            b.settings.mode = sc.mode
            b.settings.theme = themes[themeIndex]
            b.settings.alwaysOnTop = true
            for (t, g) in sc.quests { b.add(title: t, subgoal: g) }
            model.board = b
            model.editing = sc.editing
            step(0.35) { [self] in
                perform(sc.acts) { [self] in
                    let fs = fields()
                    let shownText = sc.field >= 0 && sc.field < fs.count ? shown(fs[sc.field]) : "<field gone>"
                    // field -1: the view changed (e.g. Esc left edit mode), check the model only.
                    var ok = sc.field < 0 || shownText == sc.want
                    var detail = sc.field < 0 ? "want='\(sc.want)'" : "field='\(shownText)' want='\(sc.want)'"
                    if let m = sc.model {
                        let mv = model.board.quests.isEmpty ? "<no quest>" : m(model)
                        ok = ok && mv == sc.want
                        detail += " model='\(mv)'"
                    }
                    if sc.caretAtEnd, sc.field >= 0, sc.field < fs.count, let ed = fs[sc.field].currentEditor() {
                        let caret = ed.selectedRange
                        let end = (shownText as NSString).length
                        ok = ok && caret.location == end && caret.length == 0
                        detail += " caret=\(caret.location)/\(end)"
                    }
                    if let x = sc.extra { let (xo, xd) = x(self); ok = ok && xo; if !xd.isEmpty { detail += " " + xd } }
                    check(label, ok, detail)
                    runScenario(i + 1)
                }
            }
        }
    }

    // MARK: relaunch

    /// Leaves typed HE+EN text on disk for the `--showfields` relaunch check (run by scripts/ui_test.sh).
    func relaunchSetup() {
        model.editing = false
        var b = Board(); b.settings = model.board.settings
        b.settings.mode = .cards
        b.settings.theme = .rts
        b.add(title: "Quest A", subgoal: "")
        b.add(title: "פרק 96", subgoal: "")
        model.board = b
        step(0.4) { [self] in
            perform([.click(0), .type("relaunch EN step"), TypeTest.enter, .wait(0.3), .click(1), .type("צעד אחרי הפעלה מחדש"), TypeTest.enter, .wait(0.6)]) { [self] in
                model.saveNow()
                print("INFO  left on disk for relaunch: \(model.board.quests.map(\.subgoal)) theme=\(model.board.settings.theme.rawValue)")
                finish()
            }
        }
    }

    /// `--showfields`: print what the real fields show after a fresh launch, then quit.
    func showFields() {
        setvbuf(stdout, nil, _IOLBF, 0)
        pc.show()
        step(0.6) { [self] in
            for (i, f) in fields().enumerated() { print("FIELD \(i) '\(f.stringValue)'") }
            print("THEME \(model.board.settings.theme.rawValue)")
            exit(0)
        }
    }

    func finish() {
        NSPasteboard.general.clearContents()
        if let c = clipboardBefore { NSPasteboard.general.setString(c, forType: .string) }
        let failed = results.filter { !$0.1 }.count
        print("RESULT \(results.count - failed)/\(results.count) passed")
        exit(failed == 0 ? 0 : 1)
    }

    func step(_ delay: Double, _ body: @escaping @MainActor () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { MainActor.assumeIsolated(body) }
    }
}
