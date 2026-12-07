-- Table to represent special features assigned to dungeon grid cells
CREATE TABLE IF NOT EXISTS dungeon_features (
    x INTEGER NOT NULL,
    y INTEGER NOT NULL,
    feature_type TEXT NOT NULL, -- e.g. 'treasure', 'trap'
    PRIMARY KEY (x, y),
    FOREIGN KEY (x, y) REFERENCES dungeon_grid(x, y)
);

-- Optional: add CHECK constraint for robustness if supported
-- ALTER TABLE dungeon_features
-- ADD CONSTRAINT feature_type_check CHECK (feature_type IN ('treasure','trap'));
