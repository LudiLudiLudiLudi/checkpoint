# Checkpoint (formerly SideQuest 95)

Three quests. One next step each. Without opening another 95 windows.

A small floating panel for macOS that shows the 0–5 main tasks you're working on and the current
sub-goal of each. It runs locally only: no server, no account, no telemetry, no sync, no timers, no notifications, no login item.

## Build and open (Command Line Tools, no Xcode)

```bash
cd ~/Projects/checkpoint
scripts/test.sh          # unit tests (model, storage, geometry)
scripts/build_app.sh     # -> build/next/Checkpoint.app (ad-hoc local signature)
open "build/next/Checkpoint.app"
```

Live self-test on the real panel. It uses a temporary save file and never touches your quests:

```bash
T=$(mktemp -d); SQ95_STATE=$T/state.json SQ95_OUT=$PWD/evidence \
  "build/next/Checkpoint.app/Contents/MacOS/Checkpoint" --selftest
```

Data is saved to `~/Library/Application Support/Checkpoint/state.json`. On first launch, an existing `SideQuest95` folder is moved there once (never overwrites).

## Using it

- **Menu bar `SQ95`**: Show/Hide, Edit Quests…, Always on Top, Lock Position, Compact Mode, Bring Panel Here, Quit.
- **Title bar**: drag to move (double-click toggles compact). Buttons: 📌 always on top · 🔒 lock position · ✎ edit · `_`/`□` compact/cards · `×` hide.
- **Cards**: click a card or ○ to focus it. Type the next tiny step in the ↳ line. ✓ finishes the quest (+100 XP, small quip).
- **Edit**: rename, set the sub-goal, ▲▼ reorder, ✕ drop without XP. Add up to 5 quests.
- **Keys** (only while the panel has keyboard focus): ⌘E edit, ⌘. compact, ⌘1–5 focus, ⌘W hide, Esc/⌘↩ done.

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

## Checkpoint 0.2.0 (2026-10-28)

- Renamed SideQuest 95 -> **Checkpoint** (working name). Bundle id `local.eyal.sidequest95` and data folder
  `~/Library/Application Support/SideQuest95` are unchanged, so quests, focus, position and theme carry over.
  Old theme names (`win95`, `sidequest`, `quiet`) open as Minesweeper 95.
- Four themes (edit mode, bottom row, or menu bar > Theme): Minesweeper 95, Strategy 98, LAN Party HUD,
  Y2K MP3 Player. All pixel icons are drawn in code (`PixelArt` in Theme.swift), no copied assets.
- Hebrew one-character bug: changing a live text field's alignment ends its edit. Alignment is frozen while typing.
- Headless check (no window, no menu bar item, can't activate, temp data; safe while you work):

```bash
CP_OUT=$PWD/evidence/checkpoint/themes build/next/Checkpoint.app/Contents/MacOS/Checkpoint --headless-check
```

  It types into the real fields with the fix on (must pass) and off (must break: proves the test sees the bug).
  Limits: synthetic key events straight to the window. It does not cover a physical Hebrew keyboard,
  layout switching, marked text, caret/selection or a real key window. That still needs one manual try.
- Updating: quit the running copy from the menu bar, then `open build/next/Checkpoint.app`.

## Checkpoint 0.3.0 (2026-10-28)

- **24 themes** (the 4 from 0.2.0 unchanged, pixel-identical in cards/compact snapshots, plus 20 new). Each new theme
  is built against a written reference (`ThemeID.reference`, shown as the tooltip) and changes the frame, title bar,
  buttons, focus style, pixel icons and the status/XP strip, not just colors. Names and art are original, drawn in code
  (`Themes20.swift`, `Retro.swift`: 5x7 pixel font, seven-segment digits, bars). Tahoma/Verdana are macOS system fonts.
- Groups: Desktop · Consoles · Gadgets · Screens & Net (6 each).
- **Picker**: edit mode (⌘E) > theme button at the bottom > group tabs + grid of live mini previews. Also menu bar >
  Theme (grouped). The choice saves right away; quests, sub-goals, focus and position are untouched.
- XP bars: every 5 finished quests is a level (`Board.level`, `levelProgress`). Cosmetic only.
- Quest text always uses proportional fonts: a monospaced fallback spreads Hebrew letters apart.
- Headless check now also judges every new theme (loads, all fields, valid art, WCAG contrast pairs), the caret on
  selection bars, and renders a `picker` snapshot per theme. Contact sheets: `evidence/checkpoint-030/`.
