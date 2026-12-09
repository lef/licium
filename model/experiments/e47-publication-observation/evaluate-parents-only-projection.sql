SELECT
    p.proposed_root,
    rp.parent,
    COUNT(DISTINCT p.publication),
    1
FROM publication p
JOIN root_parent rp ON rp.child = p.proposed_root
GROUP BY p.proposed_root, rp.parent
ORDER BY p.proposed_root, rp.parent;

