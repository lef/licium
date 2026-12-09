WITH protection AS (
    SELECT root_id
    FROM e73r_witness
    WHERE witness_state = 'active'
    UNION
    SELECT root_id
    FROM e73r_conflict
    WHERE conflict_state = 'unresolved'
    UNION
    SELECT root_id
    FROM e73r_publication
    WHERE publication_state = 'pending'
)
SELECT
    a.root_id,
    a.archive_state,
    CASE WHEN a.archive_state = 'verified' THEN 'yes' ELSE 'no' END,
    CASE
        WHEN p.root_id IS NOT NULL THEN 'retain'
        WHEN a.archive_state = 'verified' THEN 'release-eligible'
        ELSE 'retain'
    END
FROM e73r_archive a
LEFT JOIN protection p ON p.root_id = a.root_id
ORDER BY a.root_id;
