WITH RECURSIVE reachable (root, id) AS (
    VALUES
        ('self', 'self'),
        ('cycle2/a', 'cycle2/a'),
        ('cycle3/a', 'cycle3/a'),
        ('path/start', 'path/start'),
        ('branch/start', 'branch/start'),
        ('spur/start', 'spur/start')
    UNION
    SELECT reachable.root, pairs.value
    FROM reachable
    JOIN pairs
      ON pairs.id = reachable.id
    JOIN reference_profile
      ON reference_profile.id = pairs.id
     AND reference_profile.value = pairs.value
     AND reference_profile.kind = 'ref'
)
SELECT root, id
FROM reachable
ORDER BY root, id;

