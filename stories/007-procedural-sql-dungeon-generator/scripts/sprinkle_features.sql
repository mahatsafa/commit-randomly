-- scripts/sprinkle_features.sql
-- Randomly assign special features to dungeon grid cells

-- Remove previous features before re-sprinkling
DELETE FROM dungeon_features;

-- Number of treasures and traps to sprinkle
-- Change as desired for different dungeons
WITH params AS (
    SELECT 5 AS num_treasure, 7 AS num_trap
),

-- A pool of random eligible room or corridor cells for treasures
treasure_cells AS (
    SELECT x, y
    FROM dungeon_grid
    WHERE cell_type IN ('room','corridor')
    ORDER BY RANDOM()
    LIMIT (SELECT num_treasure FROM params)
),

-- A pool of random eligible room or corridor cells for traps
trap_cells AS (
    SELECT x, y
    FROM dungeon_grid
    WHERE cell_type IN ('room','corridor')
      AND (x, y) NOT IN (SELECT x, y FROM treasure_cells)
    ORDER BY RANDOM()
    LIMIT (SELECT num_trap FROM params)
)

-- Insert treasures
INSERT INTO dungeon_features (x, y, feature_type)
SELECT x, y, 'treasure' FROM treasure_cells;

-- Insert traps
INSERT INTO dungeon_features (x, y, feature_type)
SELECT x, y, 'trap' FROM trap_cells;
