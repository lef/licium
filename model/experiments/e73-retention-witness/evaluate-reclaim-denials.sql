SELECT
    ro.object_id,
    ro.root_id,
    CASE rw.witness_type
        WHEN 'conflict' THEN 'unresolved-conflict'
        WHEN 'inflight' THEN 'pending-publication'
        ELSE rw.witness_type
    END AS denial_reason,
    CASE rw.witness_type
        WHEN 'conflict' THEN 'conflict-root'
        WHEN 'inflight' THEN 'publication-pending'
        ELSE rw.witness_type
    END AS trigger
FROM e73_root_object ro
JOIN e73_root_witness rw
    ON rw.root_id = ro.root_id
    AND rw.witness_state = 'active'
WHERE rw.witness_type IN ('conflict', 'inflight')
ORDER BY ro.object_id, ro.root_id;
