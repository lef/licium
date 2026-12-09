WITH protection AS (
    SELECT root_id
    FROM e73r_witness
    WHERE witness_state = 'active'
    UNION ALL
    SELECT root_id
    FROM e73r_conflict
    WHERE conflict_state = 'unresolved'
    UNION ALL
    SELECT root_id
    FROM e73r_publication
    WHERE publication_state = 'pending'
),
facts AS (
    SELECT
        f.event_id,
        f.root_id,
        COUNT(DISTINCT o.object_id) AS canonical_present,
        COUNT(DISTINCT p.root_id) AS protection_count,
        MAX(CASE WHEN a.archive_state = 'verified' THEN 1 ELSE 0 END) AS verified_archive
    FROM e73r_forget_event f
    LEFT JOIN e73r_canonical_object o ON o.root_id = f.root_id
    LEFT JOIN protection p ON p.root_id = f.root_id
    LEFT JOIN e73r_archive a ON a.root_id = f.root_id
    WHERE f.event_state = 'accepted'
    GROUP BY f.event_id, f.root_id
)
SELECT
    event_id,
    root_id,
    canonical_present,
    protection_count,
    CASE
        WHEN protection_count > 0 THEN 'retain'
        WHEN verified_archive = 1 THEN 'release-eligible'
        ELSE 'retain'
    END AS after_decision
FROM facts
ORDER BY event_id;
