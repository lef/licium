-- A Value is interpreted as a reference only when the same bytes occur as an ID.
-- UNION (not UNION ALL) makes the traversal terminate in the presence of cycles.
WITH RECURSIVE reachable (id) AS (
    VALUES ('workload/run-42')
    UNION
    SELECT pairs.value
    FROM reachable
    JOIN pairs
      ON pairs.id = reachable.id
    JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
      ON known_ids.id = pairs.value
)
SELECT
    'workload-chain',
    pairs.id,
    pairs.value
FROM reachable
JOIN pairs
  ON pairs.id = reachable.id
ORDER BY pairs.id, pairs.value;

