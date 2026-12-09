SELECT pm.peer, om.observation, a.publication, a.authority_domain, a.root, a.trust_revision
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN accepted_publication a
WHERE a.publication IN ('e44-p1', 'e44-p2')
ORDER BY pm.peer, om.observation, a.publication;

