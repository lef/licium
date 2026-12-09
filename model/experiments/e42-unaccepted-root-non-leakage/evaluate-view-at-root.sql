WITH accepted AS (
    SELECT pb.root
    FROM publication pb
    JOIN attestation a ON a.publication = pb.publication
    JOIN trust_rule tr
      ON tr.authority_domain = pb.authority_domain
     AND tr.binding = a.binding
    WHERE tr.trust_revision = 'trust-v1'
)
SELECT
    o.observation,
    rs.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    CASE
      WHEN EXISTS (SELECT 1 FROM accepted a WHERE a.root = rs.root) THEN 'accepted'
      WHEN EXISTS (SELECT 1 FROM publication pb WHERE pb.root = rs.root) THEN 'unaccepted'
      ELSE 'unpublished'
    END,
    rs.id,
    rs.value
FROM observation o
JOIN root_state rs
  ON rs.root IN ('e42-r-private-unaccepted', 'e42-r-private-unpublished')
WHERE o.observation = 'obs-explicit'
  AND rs.complete = 1
ORDER BY rs.root, rs.id, rs.value;

