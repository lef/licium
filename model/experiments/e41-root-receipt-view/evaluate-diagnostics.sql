SELECT
    o.observation,
    q.root,
    'incomplete-root',
    q.member_kind,
    q.id,
    q.value,
    'missing-member'
FROM observation o
JOIN root_required q
WHERE NOT EXISTS (
    SELECT 1 FROM root_present p
    WHERE p.root = q.root
      AND p.member_kind = q.member_kind
      AND p.id = q.id
      AND p.value = q.value
)
ORDER BY o.observation, q.root, q.member_kind, q.id, q.value;
