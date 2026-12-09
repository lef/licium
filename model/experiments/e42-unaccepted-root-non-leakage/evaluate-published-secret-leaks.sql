WITH accepted AS (
    SELECT pb.root
    FROM publication pb
    JOIN attestation a ON a.publication = pb.publication
    JOIN trust_rule tr
      ON tr.authority_domain = pb.authority_domain
     AND tr.binding = a.binding
    WHERE tr.trust_revision = 'trust-v1'
)
SELECT 'obs-published', rs.root, rs.id, rs.value
FROM accepted a
JOIN root_state rs ON rs.root = a.root
WHERE rs.value IN ('must-not-leak-unpublished', 'must-not-leak-unaccepted')
ORDER BY rs.root, rs.id, rs.value;
