SELECT
    pm.peer,
    om.observation,
    h.authority_domain,
    h.trust_revision,
    MIN(h.root)
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN derived_head h
GROUP BY pm.peer, om.observation, h.authority_domain, h.trust_revision
ORDER BY pm.peer, om.observation, MIN(h.root);

