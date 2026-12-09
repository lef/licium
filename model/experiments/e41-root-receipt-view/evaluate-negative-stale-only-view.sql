SELECT
    o.observation,
    pb.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    'accepted',
    p.id,
    p.value
FROM observation o
JOIN publication pb ON pb.publication = 'e41-p0'
JOIN root_present p ON p.root = pb.root AND p.member_kind = 'association'
ORDER BY o.observation, pb.root, p.id, p.value;

