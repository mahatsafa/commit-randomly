-- scripts/generate_layout.sql
-- Procedurally place rooms and connecting corridors into dungeon_grid

-- Reset all cells back to empty before layout generation
UPDATE dungeon_grid
SET cell_type = 'empty';

-- Place rectangular room regions into the grid
UPDATE dungeon_grid
SET cell_type = 'room'
WHERE (x BETWEEN 2 AND 7 AND y BETWEEN 2 AND 6)
   OR (x BETWEEN 12 AND 18 AND y BETWEEN 3 AND 7)
   OR (x BETWEEN 4 AND 10 AND y BETWEEN 9 AND 13);

-- Connect rooms using L-shaped corridors on remaining empty cells
UPDATE dungeon_grid
SET cell_type = 'corridor'
WHERE cell_type = 'empty'
  AND (
    -- Corridor connecting Room 1 to Room 2 center
    (y = 4 AND x BETWEEN 7 AND 15)
    OR (x = 15 AND y BETWEEN 4 AND 5)
    -- Corridor connecting Room 1 to Room 3 center
    OR (x = 4 AND y BETWEEN 6 AND 11)
    OR (y = 11 AND x BETWEEN 4 AND 7)
  );
