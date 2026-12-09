SELECT root_id, protection_reason, source_kind, source_ref
FROM (
    SELECT
        root_id,
        witness_type AS protection_reason,
        'witness' AS source_kind,
        witness_id AS source_ref
    FROM e73r_witness
    WHERE witness_state = 'active'
    UNION ALL
    SELECT
        root_id,
        'unresolved-conflict',
        'conflict',
        conflict_id
    FROM e73r_conflict
    WHERE conflict_state = 'unresolved'
    UNION ALL
    SELECT
        root_id,
        'pending-publication',
        'publication',
        publication_id
    FROM e73r_publication
    WHERE publication_state = 'pending'
)
ORDER BY root_id, protection_reason, source_kind, source_ref;
