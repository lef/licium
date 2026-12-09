SELECT a.observation, a.authority_domain, a.trust_revision, a.root
FROM accepted_by_observation a
WHERE NOT EXISTS (
    SELECT 1
    FROM accepted_by_observation d
    JOIN root_ancestor ra
      ON ra.descendant = d.root
     AND ra.ancestor = a.root
    WHERE d.observation = a.observation
      AND d.trust_revision = a.trust_revision
)
ORDER BY a.observation, a.authority_domain, a.root;

