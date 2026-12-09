WITH live_pairs AS (
    SELECT
        ro.object_id,
        ro.root_id,
        COALESCE(MAX(w.witness_type), '-') AS live_reason,
        COUNT(w.witness_type) AS witness_count
    FROM e73_root_object ro
    LEFT JOIN e73_root_witness w
        ON w.root_id = ro.root_id
        AND w.witness_state = 'active'
    GROUP BY ro.object_id, ro.root_id
)
SELECT
    object_id,
    root_id,
    live_reason,
    witness_count
FROM live_pairs
WHERE witness_count > 0
ORDER BY object_id, root_id;
