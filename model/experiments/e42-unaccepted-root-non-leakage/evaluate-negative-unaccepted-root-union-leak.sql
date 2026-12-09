SELECT
    'obs-published',
    'authority-main',
    'trust-v1',
    rs.root,
    'identity-default',
    'profile-value-v1',
    'context-default',
    rs.id,
    rs.value
FROM root_state rs
WHERE rs.complete = 1
ORDER BY rs.id, rs.value;

