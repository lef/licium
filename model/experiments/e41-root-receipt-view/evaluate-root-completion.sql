WITH roots AS (
    SELECT root FROM root_required
    UNION
    SELECT root FROM root_present
), counts AS (
    SELECT
        r.root,
        (SELECT COUNT(*) FROM root_required q WHERE q.root = r.root) AS required_count,
        (SELECT COUNT(*) FROM root_present p WHERE p.root = r.root) AS present_count,
        (SELECT COUNT(*)
           FROM root_required q
          WHERE q.root = r.root
            AND NOT EXISTS (
                SELECT 1
                  FROM root_present p
                 WHERE p.root = q.root
                   AND p.member_kind = q.member_kind
                   AND p.id = q.id
                   AND p.value = q.value
            )) AS missing_count
    FROM roots r
)
SELECT
    root,
    CASE WHEN missing_count = 0 THEN 'complete' ELSE 'unavailable' END,
    required_count,
    present_count,
    missing_count
FROM counts
ORDER BY root;

