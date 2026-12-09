WITH RECURSIVE reachable (id) AS (
    VALUES ('spur/start')
    UNION
    SELECT pairs.value
    FROM reachable
    JOIN pairs
      ON pairs.id = reachable.id
    JOIN reference_profile
      ON reference_profile.id = pairs.id
     AND reference_profile.value = pairs.value
     AND reference_profile.kind = 'ref'
)
SELECT pairs.id, pairs.value
FROM reachable
JOIN pairs
  ON pairs.id = reachable.id
ORDER BY pairs.id, pairs.value;

