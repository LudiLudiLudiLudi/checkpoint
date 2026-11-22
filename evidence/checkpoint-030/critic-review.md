# Independent review (fresh read-only subagent, 2026-10-28)

Verified by reviewer: ran scripts/test.sh (30/30 pass), read full diff. Did not run headless check or app (inferred items marked).

Findings and what was done:
1. Medium - old themes: "3/3 slots full" and "Insert disk 1 of 3." changed from muted to ink. FIXED (faceInk ?? Theme.muted).
2. Low (inferred) - gallery 2pt wider than the edit area on double-frame themes. FIXED (94pt columns: 3*94+8+8+6 = 304 <= 308).
3. Low (inferred) - caret color is re-tinted on first responder and on every event; after a ⌘1-3 focus switch mid-typing it
   updates on the next keystroke, not instantly. NOT FIXED, noted as a limitation.
4. Low - gradientEnd unused, Decor.sp unused. FIXED (sparkles use gradientEnd; .sp removed).
5. Nit - WindowFrame nested inside RootView by an edit. FIXED (moved to top level).

Checked OK by reviewer: old-theme code paths equivalent, theme-switch redraws, data/migration, Hebrew typing logic untouched,
no copied assets, headless safety.
