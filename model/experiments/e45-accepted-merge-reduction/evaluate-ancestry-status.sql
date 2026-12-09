SELECT
    a.observation,
    a.authority_domain,
    a.trust_revision,
    a.root,
    CASE WHEN h.root IS NULL THEN 'accepted-ancestor' ELSE 'head' END
FROM accepted_by_observation a
LEFT JOIN head_by_observation h
  ON h.observation = a.observation
 AND h.authority_domain = a.authority_domain
 AND h.trust_revision = a.trust_revision
 AND h.root = a.root
WHERE a.observation = 'after-accepted'
ORDER BY a.observation, a.authority_domain, a.root;

