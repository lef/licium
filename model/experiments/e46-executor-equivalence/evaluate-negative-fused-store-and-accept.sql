WITH local_untrusted AS (
    SELECT pb.publication, pb.root
    FROM l.publication pb
    WHERE NOT EXISTS (
        SELECT 1 FROM l.accepted_publication a WHERE a.publication = pb.publication
    )
), measures(name, count) AS (
    SELECT 'accepted-publications', (SELECT COUNT(*) FROM local_untrusted)
    UNION ALL
    SELECT 'headset', (SELECT COUNT(*) FROM local_untrusted)
    UNION ALL
    SELECT 'intermediate-published-diagnostic', (SELECT COUNT(*) FROM local_untrusted)
    UNION ALL
    SELECT 'published-result', (SELECT COUNT(*) FROM local_untrusted)
    UNION ALL
    SELECT 'stored-objects', 0
    UNION ALL
    SELECT 'trust-diagnostics', (SELECT COUNT(*) FROM local_untrusted)
    UNION ALL
    SELECT 'view-at-root', 0
)
SELECT name, count FROM measures ORDER BY name;

