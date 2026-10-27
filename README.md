# SideQuest 95

Three quests. One next step each. Without opening another 95 windows.

A small floating panel for macOS that shows the 0–3 main tasks you're working on and the current
sub-goal of each. It runs locally only: no server, no account, no telemetry, no sync, no timers, no notifications, no login item.

## Build and open (Command Line Tools, no Xcode)

```bash
cd runs/sidequest95/app
scripts/test.sh          # unit tests (model, storage, geometry)
scripts/build_app.sh     # -> build/SideQuest 95.app (ad-hoc local signature)
open "build/SideQuest 95.app"
```

Live self-test on the real panel. It uses a temporary save file and never touches your quests:

```bash
T=$(mktemp -d); SQ95_STATE=$T/state.json SQ95_OUT=$PWD/evidence \
  "build/SideQuest 95.app/Contents/MacOS/SideQuest95" --selftest
```

Data is saved to `~/Library/Application Support/SideQuest95/state.json`.

## Using it

- **Menu bar `SQ95`**: Show/Hide, Edit Quests…, Always on Top, Lock Position, Compact Mode, Bring Panel Here, Quit.
- **Title bar**: drag to move (double-click toggles compact). Buttons: 📌 always on top · 🔒 lock position · ✎ edit · `_`/`□` compact/cards · `×` hide.
- **Cards**: click a card or ○ to focus it. Type the next tiny step in the ↳ line. ✓ finishes the quest (+100 XP, small quip).
- **Edit**: rename, set the sub-goal, ▲▼ reorder, ✕ drop without XP. Add up to 3 quests.
- **Keys** (only while the panel has keyboard focus): ⌘E edit, ⌘. compact, ⌘1–3 focus, ⌘W hide, Esc/⌘↩ done.

## Behaviour and limits (honest version)

- **Focus**: the panel is a non-activating `NSPanel`. Showing it, clicking it, or pressing ✓ or ○ doesn't bring the app forward. Clicking a text field takes the keyboard (needed to type), but the app you're in stays frontmost. Enter, Done, or Esc hands the keyboard back. While the panel holds the keyboard, AppKit reports `NSApp.isActive = true`, even though the frontmost app hasn't changed.
- **Screens**: the position is remembered per display, relative to the visible area (Dock and menu bar excluded). The panel is kept inside that area, and edges snap within 18pt. When displays change, the panel goes back to the spot you last placed it on that display. If that display is gone, it moves onto a visible screen. "Bring Panel Here" is the manual rescue.
- **Spaces and full screen**: the panel is set to join all Spaces and to be allowed beside full-screen apps (`canJoinAllSpaces`, `fullScreenAuxiliary`). macOS decides the final behaviour, so there's no promise that it overlays every full-screen app or game.
- **Not tested on real hardware here**: plugging and unplugging a real cable, a real mouse drag (synthetic mouse events need an Accessibility permission we didn't grant), and Retina vs. non-Retina side by side. The self-test simulates display changes and labels those checks `[SIMULATED]`.

## Manual check (5 minutes, on the Mac)

1. Drag the panel to a corner. It snaps gently. Quit, reopen: it comes back to the same spot.
2. Turn on 🔒. Dragging does nothing. Turn it off again.
3. Work in Chrome, then click ✓ on the panel. Chrome's menu bar should stay.
4. Type a sub-goal and press Enter. The keyboard goes back to Chrome.
5. With an external screen: put the panel there, unplug, check it's on the laptop. Replug and check it's back on the big screen.
6. Hebrew: add `פודקאסט: פרק 96`. It should align right.
