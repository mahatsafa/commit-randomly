-- Parameters: set dungeon grid width and height here
-- Change these numbers for different dungeon sizes
-- (For portability, explicit values used; can parameterize later)
DELETE FROM dungeon_grid;

WITH grid AS (
    SELECT x, y
    FROM generate_series(1, 20) AS x
    CROSS JOIN generate_series(1, 15) AS y
)
INSERT INTO dungeon_grid (x, y, cell_type)
SELECT x, y, 'empty'
FROM grid;

-- For SQLite, replace generate_series with a numbers helper table or CTE as needed.
