SELECT
    p.publication,
    ch.root,
    'not-observed',
    'stale-or-offline-candidate'
FROM publication p
JOIN current_head ch
WHERE NOT EXISTS (
    SELECT 1 FROM root_parent rp
    WHERE rp.child = p.proposed_root AND rp.parent = ch.root
)
ORDER BY p.publication, ch.root;

