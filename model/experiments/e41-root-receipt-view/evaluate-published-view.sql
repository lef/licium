WITH accepted AS (
    SELECT pb.authority_domain, pb.root, tr.trust_revision
    FROM publication pb
    JOIN attestation a ON a.publication = pb.publication
    JOIN observation o ON o.observation = 'obs-after-write'
    JOIN trust_rule tr
      ON tr.trust_revision = o.trust_revision
     AND tr.authority_domain = pb.authority_domain
     AND tr.binding = a.binding
)
SELECT
    o.observation,
    a.authority_domain,
    a.trust_revision,
    a.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    'accepted',
    p.id,
    p.value
FROM observation o
JOIN accepted a
JOIN root_present p ON p.root = a.root AND p.member_kind = 'association'
ORDER BY o.observation, a.authority_domain, p.id, p.value;

