-- Negative control: ignore the missing Profile and fall back to byte equality.
WITH RECURSIVE reachable(id) AS (
    VALUES ('start')
    UNION
    SELECT pairs.value FROM reachable JOIN pairs ON pairs.id = reachable.id
)
SELECT pairs.id, pairs.value
FROM reachable JOIN pairs ON pairs.id = reachable.id
WHERE pairs.value = 'sensitive-value'
ORDER BY pairs.id, pairs.value;
