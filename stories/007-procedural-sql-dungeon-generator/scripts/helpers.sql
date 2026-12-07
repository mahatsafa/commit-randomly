-- Helper CTE for SQLite to mimic generate_series (1 to N)
-- Usage: SELECT x FROM numbers WHERE x BETWEEN 1 AND 20;
WITH RECURSIVE numbers(x) AS (
    SELECT 1
    UNION ALL
    SELECT x+1 FROM numbers WHERE x < 100
)
-- Example usage (not executed here, just for later reference):
-- SELECT x FROM numbers WHERE x BETWEEN 1 AND 20;
