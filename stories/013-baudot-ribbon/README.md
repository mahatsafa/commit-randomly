# Baudot Ribbon

In the 1960s, news services transmitted messages over teleprinters using 5-bit punched paper tape. Baudot Ribbon is an OCaml experiment that emulates the mechanical physics and state-shift decoding of Baudot teletype machines. It processes raw 5-hole tape patterns into terminal output complete with LTRS/FIGS shifts, mechanical carriage drift, and simulated ink ribbon wear.

**Language:** OCaml

**Run:** dune exec baudot_ribbon -- decode samples/news_feed.tape

## Progress log

- 2026-12-16 17:12 — feat: implement Baudot character maps and ASCII tape parser
- 2026-12-16 17:20 — feat: add stateful Baudot stream decoder with shift and control handling
- 2026-12-16 17:28 — feat: implement carriage and bell simulation in teleprinter engine
- 2026-12-16 17:55 — feat: simulate ink ribbon wear and character fade in teleprinter output
- 2026-12-16 18:20 — feat: animated CLI teleprinter with real-time tape playback
- 2026-12-16 22:03 — feat: add plain text to 5-hole Baudot tape encoder with shift logic
- 2026-12-17 16:20 — feat: add diagnostic tape inspector CLI and tape analysis module
