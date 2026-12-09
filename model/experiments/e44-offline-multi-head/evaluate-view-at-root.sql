SELECT
    pm.peer,
    om.observation,
    h.root,
    'identity-default',
    'profile-value-v1',
    'context-default',
    'accepted',
    so.id,
    so.value
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN derived_head h
JOIN root_member rm ON rm.root = h.root
JOIN state_object so ON so.object_id = rm.object_id
WHERE h.root IN ('e44-r1', 'e44-r2')
ORDER BY pm.peer, h.root, so.id, so.value;

