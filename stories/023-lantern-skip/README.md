# Lantern Skip

A night watch on a made-up breakwater keeps one slip per lantern and hates rewriting the whole ledger after every wick trim. The watch builds a skip list from scratch whose express-lane height comes from how many times a lantern flickered, not from a coin toss. One small module replays an evening of inserts, lookups, and a single burned-out removal.

**Language:** JavaScript

**Run:** node demo.js

## Progress log

- 2026-12-31 17:00 — feat: add skip list with a level-4 head sentinel
- 2026-12-31 18:18 — feat: insert lanterns by flicker-derived lane height
- 2026-12-31 20:29 — feat: find a lantern id across express lanes
- 2026-12-31 21:09 — feat: implement removal of lantern nodes across express lanes
