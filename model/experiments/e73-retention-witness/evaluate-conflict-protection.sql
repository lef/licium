SELECT
    rw.root_id,
    CASE rw.witness_type
        WHEN 'conflict' THEN 'unresolved-conflict'
        WHEN 'inflight' THEN 'pending-publication'
        ELSE rw.witness_type
    END AS conflict_reason,
    CASE rw.witness_type
        WHEN 'conflict' THEN 'conflict-root'
        WHEN 'inflight' THEN 'publication-hold'
        ELSE rw.witness_type
    END AS protector,
    COALESCE(p.publication_id, rw.witness_type || ':' || rw.root_id) AS source_reference
FROM e73_root_witness rw
LEFT JOIN e73_publication p
    ON p.root_id = rw.root_id
    AND p.publication_state IN ('pending', 'unresolved')
WHERE rw.witness_state = 'active'
  AND rw.witness_type IN ('conflict', 'inflight')
ORDER BY rw.root_id;
