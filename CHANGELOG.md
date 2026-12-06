# Changelog

## 0.4.0 (2026-12-06)

- **Hits** theme group, 4 new themes (28 total): Pitch 94 (16-bit soccer), Wanted City (top-down crime city),
  Lounge Lizard 87 (80s EGA adventure), Uh-Oh! Pager (ICQ-style contact list). Original names and art, drawn in code.
- New building blocks: mown-grass backdrop, road band, scoreboard / wanted-stars / adventure-score / pager status strips.
- Pixel font gains `$` and `'`.
- Prepared for open source: MIT license, contributing guide, CI, bundle id overridable with `CP_BUNDLE_ID`.

## 0.3.0 (2026-10-28)

- **24 themes** (the 4 from 0.2.0 unchanged, plus 20 new), in four groups: Desktop · Consoles · Gadgets · Screens & Net.
  Each changes the frame, title bar, buttons, focus style, pixel icons and status strip, not just colors.
- Theme picker in edit mode: group tabs plus a grid of live mini previews. Also menu bar > Theme.
- XP levels: every 5 finished quests is a level. Cosmetic only.
- Quest text always uses proportional fonts (a monospaced fallback spreads Hebrew letters apart).
- Headless check judges every theme (loads, all fields, valid art, WCAG contrast) and the caret on selection bars.

## 0.2.0 (2026-10-28)

- Renamed SideQuest 95 to **Checkpoint**. Old theme names (`win95`, `sidequest`, `quiet`) open as Minesweeper 95.
  The old `~/Library/Application Support/SideQuest95` folder is moved to `Checkpoint` once (never overwrites).
- Four themes: Minesweeper 95, Strategy 98, LAN Party HUD, Y2K MP3 Player.
- Fixed: changing a live text field's alignment ended the edit after one Hebrew character. Alignment is frozen while typing.
- Headless check (no window, temp data) that types into the real fields with the fix on (must pass) and off (must break).
