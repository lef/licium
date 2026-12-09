WITH objects AS (
    SELECT DISTINCT object_id
    FROM e73_root_object
),
policy_cells AS (
    SELECT
        p.policy_id,
        o.object_id
    FROM e73_policy p
    CROSS JOIN objects o
),
coverage AS (
    SELECT
        pc.policy_id,
        pc.object_id,
        w.witness_type,
        pa.witness_type AS allowed_witness
    FROM policy_cells pc
    LEFT JOIN e73_root_object ro
        ON ro.object_id = pc.object_id
    LEFT JOIN e73_root_witness w
        ON w.root_id = ro.root_id
        AND w.witness_state = 'active'
    LEFT JOIN e73_policy_allow pa
        ON pa.policy_id = pc.policy_id
        AND pa.witness_type = w.witness_type
    GROUP BY pc.policy_id, pc.object_id, w.witness_type, pa.witness_type
)
SELECT
    policy_id,
    object_id,
    CASE
        WHEN SUM(CASE WHEN allowed_witness IS NOT NULL THEN 1 ELSE 0 END) > 0 THEN 'retained'
        ELSE 'candidate'
    END AS retained_for,
    CASE
        WHEN SUM(CASE WHEN allowed_witness IS NOT NULL THEN 1 ELSE 0 END) > 0 THEN 'retained'
        WHEN SUM(CASE WHEN witness_type IS NOT NULL THEN 1 ELSE 0 END) > 0 THEN 'policy-restricted'
        ELSE 'orphan'
    END AS availability_class,
    CASE
        WHEN SUM(CASE WHEN witness_type IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 'none'
        WHEN COUNT(DISTINCT witness_type) = 1 THEN MIN(CASE WHEN witness_type IS NOT NULL THEN witness_type END)
        ELSE 'multiple'
    END AS witness_state
FROM coverage
GROUP BY policy_id, object_id
ORDER BY policy_id, object_id;
