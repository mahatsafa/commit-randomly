-- Table to represent a grid cell in the dungeon
CREATE TABLE IF NOT EXISTS dungeon_grid (
    x INTEGER NOT NULL,
    y INTEGER NOT NULL,
    cell_type TEXT NOT NULL DEFAULT 'empty', -- e.g. 'empty', 'room', 'corridor'
    PRIMARY KEY (x, y)
);

-- Optional: a simple enum constraint on cell_type for robustness (for SQLite/Postgres)
-- Uncomment if your RDBMS supports it, otherwise skip
-- ALTER TABLE dungeon_grid
-- ADD CONSTRAINT cell_type_check CHECK (cell_type IN ('empty','room','corridor'));
