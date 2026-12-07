-- scripts/render_map.sql
-- Query to render the dungeon grid as an ASCII representation
-- Legend: '#' = empty wall, '.' = room, '+' = corridor
--           '$' = treasure, '^' = trap

SELECT y,
       GROUP_CONCAT(
           CASE
               WHEN feature_type = 'treasure' THEN '$'
               WHEN feature_type = 'trap' THEN '^'
               WHEN cell_type = 'room' THEN '.'
               WHEN cell_type = 'corridor' THEN '+'
               ELSE '#'
           END,
           ''
       ) AS dungeon_map
FROM (
    SELECT g.x, g.y, g.cell_type, f.feature_type
    FROM dungeon_grid g
    LEFT JOIN dungeon_features f
      ON g.x = f.x AND g.y = f.y
    ORDER BY g.y ASC, g.x ASC
) AS sorted_grid
GROUP BY y
ORDER BY y ASC;
