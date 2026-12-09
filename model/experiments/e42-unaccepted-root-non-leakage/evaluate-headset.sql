WITH accepted AS (
    SELECT pb.authority_domain, pb.root, tr.trust_revision
    FROM publication pb
    JOIN attestation a ON a.publication = pb.publication
    JOIN trust_rule tr
      ON tr.authority_domain = pb.authority_domain
     AND tr.binding = a.binding
    WHERE tr.trust_revision = 'trust-v1'
)
SELECT 'obs-published', authority_domain, trust_revision, root
FROM accepted
ORDER BY authority_domain, root;

