#!/bin/bash
# UI checks on the FINAL built .app (not the debug binary). Uses temp save files only.
#  1. --typetest: real click + key events into every text field, all themes (typing regression).
#  2. relaunch: a new process reads the typed text back from disk and shows it in the fields.
#  3. --selftest per theme: panel behaviour + screenshots into evidence/themes/<theme>/.
# Safe to run while someone uses the Mac: the test panel ignores real clicks, so it never takes their typing.
set -uo pipefail
cd "$(dirname "$0")/.."
BIN="build/next/Checkpoint.app/Contents/MacOS/SideQuest95"
OUT=evidence/ui
mkdir -p "$OUT"
fail=0
T=$(mktemp -d)
SQ95_STATE=$T/state.json perl -e 'alarm 600; exec @ARGV' "$BIN" --typetest | tee "$OUT/typetest.txt" || fail=1
echo "--- relaunch" | tee "$OUT/relaunch.txt"
SQ95_STATE=$T/state.json perl -e 'alarm 30; exec @ARGV' "$BIN" --showfields | tee -a "$OUT/relaunch.txt"
grep -q "FIELD 0 'relaunch EN step'" "$OUT/relaunch.txt" && grep -q "FIELD 1 'צעד אחרי הפעלה מחדש'" "$OUT/relaunch.txt" \
  && grep -q "THEME win95" "$OUT/relaunch.txt" && echo "PASS  relaunch shows typed HE+EN text and theme" | tee -a "$OUT/relaunch.txt" \
  || { echo "FAIL  relaunch" | tee -a "$OUT/relaunch.txt"; fail=1; }
for th in sidequest win95 quiet; do
  T=$(mktemp -d)
  SQ95_THEME=$th SQ95_STATE=$T/state.json SQ95_OUT=evidence/themes/$th perl -e 'alarm 120; exec @ARGV' "$BIN" --selftest \
    | tee "$OUT/selftest-$th.txt" || fail=1
done
exit $fail
