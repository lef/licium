WITH RECURSIVE reachable (id) AS (
    VALUES ('spur/start')
    UNION
    SELECT pairs.value
    FROM reachable
    JOIN pairs
      ON pairs.id = reachable.id
    JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
      ON known_ids.id = pairs.value
)
SELECT pairs.id, pairs.value
FROM reachable
JOIN pairs
  ON pairs.id = reachable.id
ORDER BY pairs.id, pairs.value;

