WITH concurrent AS (
    SELECT authority_domain, trust_revision
    FROM derived_head
    GROUP BY authority_domain, trust_revision
    HAVING COUNT(*) > 1
)
SELECT pm.peer, om.observation, 'concurrent-heads', h.root
FROM peer_meta pm
CROSS JOIN observation_meta om
JOIN derived_head h
JOIN concurrent c
  ON c.authority_domain = h.authority_domain
 AND c.trust_revision = h.trust_revision
ORDER BY pm.peer, om.observation, h.root;
