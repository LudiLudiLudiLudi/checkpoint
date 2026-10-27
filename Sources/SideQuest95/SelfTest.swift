import AppKit
import SideQuestCore

/// `SideQuest95 --selftest`: drives the REAL panel in the running app (no mocks) and prints
/// PASS/FAIL lines. Uses SQ95_STATE (temp file) so it never touches your real quests.
/// Writes PNG snapshots of the live panel to SQ95_OUT if set.
/// Display connect/disconnect is SIMULATED by moving the panel off every screen and calling the
/// same handler the system notification calls; a real cable test is separate (see README).
@MainActor
final class SelfTest {
    let app: AppDelegate
    var results: [(String, Bool, String)] = []
    let out = ProcessInfo.processInfo.environment["SQ95_OUT"].map { URL(fileURLWithPath: $0) }

    init(app: AppDelegate) { self.app = app }

    var pc: PanelController { app.panel }
    var panel: QuestPanel { app.panel.panel }
    var model: AppModel { app.model }

    func check(_ name: String, _ ok: Bool, _ detail: String = "") {
        results.append((name, ok, detail))
        print("\(ok ? "PASS" : "FAIL")  \(name)\(detail.isEmpty ? "" : "  — \(detail)")")
    }

    func run() {
        setvbuf(stdout, nil, _IOLBF, 0)
        // Real clicks pass through while the test runs, so it can't grab someone's typing.
        panel.ignoresMouseEvents = true
        if let t = ProcessInfo.processInfo.environment["SQ95_THEME"].flatMap(ThemeID.init(rawValue:)) {
            model.board.settings.theme = t
        }
        let frontBefore = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "?"
        for (i, s) in NSScreen.screens.enumerated() {
            print("INFO  screen \(i) id=\(s.displayID) frame=\(s.frame) visible=\(s.visibleFrame) scale=\(s.backingScaleFactor)")
        }
        pc.show()
        step(0.6) { [self] in
            let frontAfter = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "?"
            check("no focus steal: app not activated on show", !NSApp.isActive, "NSApp.isActive=\(NSApp.isActive)")
            check("no focus steal: frontmost app unchanged", frontBefore == frontAfter, "\(frontBefore) -> \(frontAfter)")
            check("no focus steal: panel not key on show", !panel.isKeyWindow)
            check("panel is non-activating", panel.styleMask.contains(.nonactivatingPanel))
            check("panel visible", panel.isVisible && panel.occlusionState.contains(.visible),
                  "occlusion=\(panel.occlusionState.rawValue)")
            check("joins all Spaces + full-screen auxiliary",
                  panel.collectionBehavior.contains(.canJoinAllSpaces) && panel.collectionBehavior.contains(.fullScreenAuxiliary))

            model.board.settings.alwaysOnTop = true
            step(0.1) { [self] in
                check("always-on-top ON -> floating level", panel.level == .floating)
                model.board.settings.alwaysOnTop = false
                step(0.1) { [self] in
                    check("always-on-top OFF -> normal level", panel.level == .normal)
                    model.board.settings.alwaysOnTop = true
                    model.board.settings.positionLocked = true
                    step(0.1) { [self] in
                        check("lock position -> not movable", !panel.isMovable && !panel.isMovableByWindowBackground)
                        model.board.settings.positionLocked = false
                        step(0.1) { [self] in
                            check("unlock -> movable", panel.isMovable)
                            snapTests()
                        }
                    }
                }
            }
        }
    }

    func snapTests() {
        guard let screen = panel.screen ?? NSScreen.main else { check("has screen", false); return finish() }
        let vf = screen.visibleFrame
        let w = panel.frame.width, h = panel.frame.height
        // Drop it 6pt from the right edge: should snap to 8pt margin.
        panel.setFrameOrigin(NSPoint(x: vf.maxX - w - 6, y: vf.midY - h / 2))
        step(0.7) { [self] in
            check("edge snap near right edge", abs(panel.frame.maxX - (vf.maxX - PanelGeometry.margin)) < 0.5,
                  "maxX=\(panel.frame.maxX) expected=\(vf.maxX - PanelGeometry.margin)")
            check("position remembered for display \(screen.displayID)",
                  model.board.settings.positions[screen.displayID] != nil && model.board.settings.lastDisplay == screen.displayID)
            // Drop it in the middle: should stay exactly there (no magnet in open space).
            let mid = NSPoint(x: (vf.midX - w / 2).rounded(), y: (vf.midY - h / 2).rounded())
            panel.setFrameOrigin(mid)
            step(0.7) { [self] in
                check("free placement in middle is kept", panel.frame.origin == mid, "\(panel.frame.origin) vs \(mid)")
                // Push it past the screen edge: should be clamped back inside the visible frame.
                panel.setFrameOrigin(NSPoint(x: vf.maxX - w / 2, y: vf.maxY))
                step(0.7) { [self] in
                    check("dragged past edge -> clamped inside visible frame (Dock/menu bar respected)",
                          vf.contains(panel.frame), "\(panel.frame) in \(vf)")
                    panel.setFrameOrigin(mid)
                    step(0.7) { [self] in lostPanelTest(remembered: panel.frame) }
                }
            }
        }
    }

    func lostPanelTest(remembered: NSRect) {
        // SIMULATION of a display being unplugged: panel ends up on no screen.
        panel.setFrameOrigin(NSPoint(x: 100_000, y: 100_000))
        pc.ensureOnScreen()   // same handler as didChangeScreenParametersNotification
        let frames = NSScreen.screens.map(\.visibleFrame)
        check("[SIMULATED] lost panel recovered onto a screen (unplug)",
              !PanelGeometry.isLost(panel.frame, visibleFrames: frames), "\(panel.frame)")
        check("[SIMULATED] recovered to remembered spot", abs(panel.frame.minX - remembered.minX) < 1 && abs(panel.frame.maxY - remembered.maxY) < 1,
              "\(panel.frame.origin) vs \(remembered.origin)")
        replugTest(remembered: remembered)
    }

    func replugTest(remembered: NSRect) {
        // SIMULATION of macOS moving the panel during a display change: that move must not be saved,
        // and the panel returns to the user's spot on the display it was placed on.
        let saved = model.board.settings.positions
        pc.screensChanged()
        panel.setFrameOrigin(NSPoint(x: 20, y: 20))   // what macOS does to windows on a removed display
        step(1.0) { [self] in
            check("[SIMULATED] display change: system move not saved", model.board.settings.positions == saved)
            check("[SIMULATED] display change: back to user's spot",
                  abs(panel.frame.minX - remembered.minX) < 1 && abs(panel.frame.maxY - remembered.maxY) < 1,
                  "\(panel.frame.origin) vs \(remembered.origin)")
            step(1.0) { [self] in focusTypingTest() }
        }
    }

    func focusTypingTest() {
        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "?"
        app.editQuests()   // menu "Edit Quests…" path: takes the keyboard
        step(0.4) { [self] in
            // User asked to edit, so taking the keyboard is intended. What must NOT change is the
            // frontmost app (menu bar owner) the user is working in.
            let during = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "?"
            check("edit from menu: panel takes keyboard, frontmost app unchanged",
                  panel.isKeyWindow && during == front,
                  "key=\(panel.isKeyWindow) frontmost \(front) -> \(during) NSApp.isActive=\(NSApp.isActive)")
            model.editing = false
            NotificationCenter.default.post(name: .sq95EndTyping, object: nil)
            step(0.4) { [self] in
                let after = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "?"
                check("after Done: panel gives keyboard back, frontmost app unchanged",
                      !panel.isKeyWindow && !NSApp.isActive && front == after, "\(front) -> \(after)")
                dataTests()
            }
        }
    }

    func dataTests() {
        var fresh = Board()
        fresh.settings = model.board.settings   // keep remembered positions
        model.board = fresh
        model.board.settings.mode = .cards
        model.board.add(title: "פודקאסט: פרק 96", subgoal: "לסגור פתיח של 30 שניות")
        model.board.add(title: "Proposal deck for Acme", subgoal: "Slide 4: pricing table")
        model.board.add(title: "SideQuest 95 feedback", subgoal: "")
        if let second = model.board.quests.dropFirst().first { model.board.focus(second.id) }
        step(0.5) { [self] in
            snapshot("cards")
            let h1 = panel.frame.height
            model.board.settings.mode = .compact
            step(0.5) { [self] in
                snapshot("compact")
                check("compact is smaller than cards", panel.frame.height < h1, "\(panel.frame.height) < \(h1)")
                model.board.focus(model.board.quests[0].id)
                step(0.5) { [self] in
                snapshot("compact-hebrew")
                model.board.settings.mode = .cards
                model.editing = true
                step(0.5) { [self] in
                    snapshot("edit")
                    model.editing = false
                    let id = model.board.quests[0].id
                    model.finish(id)
                    step(0.5) { [self] in
                        snapshot("after-finish")
                        check("finish removes quest, +1 count, shows quip",
                              model.board.quests.count == 2 && model.board.completedCount == 1 && model.status != nil,
                              model.status ?? "")
                        persistenceTests()
                    }
                }
                }
            }
        }
    }

    func persistenceTests() {
        model.saveNow()
        let (loaded, result) = model.store.load()
        check("save + reload gives identical board", loaded == model.board && result == .loaded)
        // Simulate quit + reopen: a fresh controller built from disk lands on the same spot.
        let reopened = PanelController(model: AppModel(store: model.store))
        check("reopen restores position (top-left)",
              abs(reopened.panel.frame.minX - panel.frame.minX) < 1 && abs(reopened.panel.frame.maxY - panel.frame.maxY) < 1,
              "\(reopened.panel.frame.origin) vs \(panel.frame.origin)")
        reopened.panel.orderOut(nil)

        let bad = model.store.url.deletingLastPathComponent().appendingPathComponent("bad/state.json")
        try? FileManager.default.createDirectory(at: bad.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? Data("\u{0}\u{1}garbage".utf8).write(to: bad)
        let recovered = AppModel(store: Store(url: bad))
        let backups = (try? FileManager.default.contentsOfDirectory(atPath: bad.deletingLastPathComponent().path)) ?? []
        check("corrupt save file -> app starts empty with notice, backup kept",
              recovered.notice != nil && recovered.board.quests.isEmpty && backups.contains { $0.hasPrefix("state.corrupt-") },
              backups.joined(separator: ","))
        check("still no focus steal at end", !NSApp.isActive)
        finish()
    }

    func snapshot(_ name: String) {
        pc.fitToContent()
        guard let out, let v = panel.contentView,
              let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { return }
        v.cacheDisplay(in: v.bounds, to: rep)
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        try? rep.representation(using: .png, properties: [:])?.write(to: out.appendingPathComponent("\(name).png"))
        print("INFO  snapshot \(name).png \(Int(v.bounds.width))x\(Int(v.bounds.height))pt @\(panel.backingScaleFactor)x window=\(panel.windowNumber)")
    }

    func finish() {
        let failed = results.filter { !$0.1 }.count
        print("RESULT \(results.count - failed)/\(results.count) passed")
        exit(failed == 0 ? 0 : 1)
    }

    private func step(_ delay: Double, _ body: @escaping @MainActor () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { MainActor.assumeIsolated(body) }
    }
}
