# Drawer Tide Codec

In a one-room shed workshop, the same three drawers open in nearly the same order every morning. Writing that routine out in full feels wasteful, so a tiny Scala experiment turns drawer names into tide-mark characters and collapses the repeats. The compact form is meant to be read aloud, then expanded back into the checklist so a missing step is obvious.

**Language:** Scala

**Run:** scala-cli run .

## Progress log

- 2026-12-03 17:48 — feat: add drawer names and an ordered opening list
- 2026-12-03 21:02 — feat: seed the morning routine and print a checklist
- 2026-12-04 08:57 — feat: encode routines as tide-mark strings using drawer mapping
- 2026-12-04 11:41 — feat: run-length encode tide-mark string for fewer repeated marks
- 2026-12-04 16:41 — feat: substitute common tide-mark pairs with habit tokens
- 2026-12-04 20:22 — feat: decode habit tokens and report routine mismatches
- 2026-12-04 21:42 — feat: print checklist, tide-marks, and restored routine in main entry
