WITH RECURSIVE walk (id, depth) AS (
    VALUES ('cycle3/a', 0)
    UNION ALL
    SELECT pairs.value, walk.depth + 1
    FROM walk
    JOIN pairs
      ON pairs.id = walk.id
    JOIN reference_profile
      ON reference_profile.id = pairs.id
     AND reference_profile.value = pairs.value
     AND reference_profile.kind = 'ref'
    WHERE walk.depth < 1
), records (record_kind, depth, detail) AS (
    SELECT 'visited', depth, id
    FROM walk
    UNION ALL
    SELECT 'cutoff', walk.depth, walk.id || '->' || pairs.value
    FROM walk
    JOIN pairs
      ON pairs.id = walk.id
    JOIN reference_profile
      ON reference_profile.id = pairs.id
     AND reference_profile.value = pairs.value
     AND reference_profile.kind = 'ref'
    WHERE walk.depth = 1
)
SELECT record_kind, depth, detail
FROM records
ORDER BY record_kind, depth, detail;

