SELECT pm.peer, om.observation, h.authority_domain, h.trust_revision, h.root
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN derived_head h
ORDER BY pm.peer, om.observation, h.root;

