SELECT
    'after-accepted',
    rs.root,
    'identity-default',
    'profile-value-v1',
    'context-default',
    'accepted-ancestor',
    rs.id,
    rs.value
FROM root_state rs
WHERE rs.root IN ('e45-r1', 'e45-r2')
ORDER BY rs.root, rs.id, rs.value;
