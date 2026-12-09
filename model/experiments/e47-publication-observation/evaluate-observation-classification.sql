WITH observed_not_parent AS (
    SELECT p.publication, o.observed_head AS head
    FROM publication p
    JOIN publication_observed_head o ON o.publication = p.publication
    JOIN current_head ch ON ch.root = o.observed_head
    WHERE NOT EXISTS (
        SELECT 1 FROM root_parent rp
        WHERE rp.child = p.proposed_root AND rp.parent = o.observed_head
    )
), not_observed AS (
    SELECT p.publication, ch.root AS head
    FROM publication p
    JOIN current_head ch
    WHERE NOT EXISTS (
        SELECT 1 FROM publication_observed_head o
        WHERE o.publication = p.publication AND o.observed_head = ch.root
    )
      AND NOT EXISTS (
        SELECT 1
        FROM publication_observed_head o
        WHERE o.publication = p.publication
          AND NOT EXISTS (SELECT 1 FROM known_root kr WHERE kr.root = o.observed_head)
      )
), unverifiable AS (
    SELECT p.publication, o.observed_head AS head
    FROM publication p
    JOIN publication_observed_head o ON o.publication = p.publication
    WHERE NOT EXISTS (SELECT 1 FROM known_root kr WHERE kr.root = o.observed_head)
)
SELECT publication, head, 'observed-not-parent', 'deliberate-nonmerge-candidate'
FROM observed_not_parent
UNION ALL
SELECT publication, head, 'not-observed', 'stale-or-offline-candidate'
FROM not_observed
UNION ALL
SELECT publication, head, 'unverifiable-observed-head', 'snapshot-relative-warning'
FROM unverifiable
ORDER BY publication, head;
