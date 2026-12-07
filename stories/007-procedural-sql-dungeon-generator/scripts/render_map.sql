-- scripts/render_map.sql
-- Query to render the dungeon grid as an ASCII representation
-- Legend: '#' = empty wall, '.' = room, '+' = corridor

SELECT y,
       GROUP_CONCAT(
           CASE cell_type
               WHEN 'room' THEN '.'
               WHEN 'corridor' THEN '+'
               ELSE '#'
           END,
           ''
       ) AS dungeon_map
FROM (
    SELECT x, y, cell_type
    FROM dungeon_grid
    ORDER BY y ASC, x ASC
) AS sorted_grid
GROUP BY y
ORDER BY y ASC;
