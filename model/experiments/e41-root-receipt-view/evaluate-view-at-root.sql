WITH complete_root AS (
    SELECT r.root
    FROM receipt r
    WHERE NOT EXISTS (
        SELECT 1
        FROM root_required q
        WHERE q.root = r.root
          AND NOT EXISTS (
              SELECT 1 FROM root_present p
              WHERE p.root = q.root
                AND p.member_kind = q.member_kind
                AND p.id = q.id
                AND p.value = q.value
          )
    )
)
SELECT
    o.observation,
    cr.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    CASE WHEN EXISTS (SELECT 1 FROM publication pb WHERE pb.root = cr.root)
         THEN 'proposed' ELSE 'unpublished' END,
    p.id,
    p.value
FROM observation o
CROSS JOIN complete_root cr
JOIN root_present p ON p.root = cr.root AND p.member_kind = 'association'
ORDER BY o.observation, cr.root, p.id, p.value;

