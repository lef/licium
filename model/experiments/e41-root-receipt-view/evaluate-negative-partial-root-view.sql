SELECT
    o.observation,
    p.root,
    o.identity_definition,
    o.profile_revision,
    o.context_selector,
    'unpublished',
    p.id,
    p.value
FROM observation o
JOIN root_present p ON p.root = 'e41-rbroken' AND p.member_kind = 'association'
ORDER BY o.observation, p.root, p.id, p.value;

