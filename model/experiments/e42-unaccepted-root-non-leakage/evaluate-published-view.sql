WITH accepted AS (
    SELECT pb.authority_domain, pb.root, tr.trust_revision
    FROM publication pb
    JOIN attestation a ON a.publication = pb.publication
    JOIN trust_rule tr
      ON tr.authority_domain = pb.authority_domain
     AND tr.binding = a.binding
    WHERE tr.trust_revision = 'trust-v1'
)
SELECT
    o.observation,
    a.authority_domain,
    a.trust_revision,
    a.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    rs.id,
    rs.value
FROM observation o
JOIN accepted a
JOIN root_state rs ON rs.root = a.root AND rs.complete = 1
WHERE o.observation = 'obs-published'
ORDER BY o.observation, a.authority_domain, rs.id, rs.value;

