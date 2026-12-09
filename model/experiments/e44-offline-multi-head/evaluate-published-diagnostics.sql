SELECT
    pm.peer,
    om.observation,
    h.authority_domain,
    h.trust_revision,
    'identity-default',
    'profile-require-single-head-v1',
    'context-default',
    'concurrent-heads',
    COUNT(*)
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN derived_head h
GROUP BY pm.peer, om.observation, h.authority_domain, h.trust_revision
HAVING COUNT(*) > 1
ORDER BY pm.peer, om.observation;

