WITH RECURSIVE reachable (id) AS (
    VALUES ('path/start')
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
SELECT id
FROM reachable
ORDER BY id;

