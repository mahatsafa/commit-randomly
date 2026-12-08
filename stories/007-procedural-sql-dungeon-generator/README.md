# Procedural Dungeon Map Generator in SQL

Explore how SQL can be used to procedurally generate dungeon maps as grids with random features. This experiment demonstrates surprising expressiveness in SQL for content generation, assembling rooms, corridors, and special tiles with simple queries. The results can seed dungeon-crawling games or visualizations, and hint at unconventional uses for familiar database tools.

**Language:** SQL

**Run:** sqlite3 dungeon.db < main.sql

## Progress log

- 2026-12-07 18:13 — feat: initialize dungeon grid table with coordinates and cell type
- 2026-12-07 21:44 — feat: add room and corridor generation scripts
- 2026-12-07 22:05 — feat: sprinkle treasure and traps onto random dungeon cells
