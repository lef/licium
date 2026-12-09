SELECT
    id,
    value,
    CASE substr(value, 1, 2)
        WHEN 'R:' THEN 'ref'
        WHEN 'L:' THEN 'literal'
    END AS interpreted_kind,
    substr(value, 3) AS payload
FROM pairs
WHERE substr(value, 1, 2) IN ('R:', 'L:')
ORDER BY id, value;

