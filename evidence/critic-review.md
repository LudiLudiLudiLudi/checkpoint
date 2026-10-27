# Independent critic review (2026-10-27)

Reviewer: separate Claude subagent (Quinn, QA role) with a fresh context. It got the code, not the developer's conclusions. It was read-only and ran the commands itself.
What it ran: unit tests (18/18 at the time), build_app.sh, the live --selftest (22/22), and it viewed the cards, compact-hebrew and edit PNGs. It also read every source file.
Verdict: PASS WITH FIXES, no blockers.

Should-fix items, all fixed after the review:
1. Crash if there are no screens (screens[0]): guarded. ensureOnScreen and settle wait instead.
2. No README, Spaces and full-screen not documented: README added, with limits and a manual checklist.
3. A real unplug would overwrite the remembered position with the spot macOS moved the panel to: saves are now suppressed for 1.5s after a display change, and the panel goes back to the user's spot. Covered by a new [SIMULATED] self-test.
4. Unreadable files were treated as fresh and then overwritten, `{}` was overwritten, and backup names could collide: an unreadable file now blocks saving with a notice, foreign JSON goes to a backup, and backup names get a unique suffix. 3 new unit tests.
5. Kill or logout lost up to 0.4s of typing: there's a SIGTERM handler that saves first, and the panel saves on hide and on Enter.
6. Focus-steal evidence was thin: a new self-test covers the menu "Edit" path and the hand-back after Done. After Done, Enter or Esc, the keyboard goes back to the app you were in.

Nice-to-have: the field length is now capped while typing. Not done: undo for ✕ delete, and moving the ▶ marker in compact Hebrew.
Not covered by anyone: a real cable unplug and a real mouse drag (synthetic events are blocked without an Accessibility permission). These are on the manual checklist in the README.
