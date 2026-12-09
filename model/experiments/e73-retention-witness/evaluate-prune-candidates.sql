WITH candidate_scan AS (
    SELECT
        p.policy_id,
        ro.object_id,
        ro.root_id,
        rw.witness_type,
        pa.witness_type AS allowed_witness
    FROM e73_root_object ro
    CROSS JOIN e73_policy p
    LEFT JOIN e73_root_witness rw
        ON rw.root_id = ro.root_id
        AND rw.witness_state = 'active'
    LEFT JOIN e73_policy_allow pa
        ON pa.policy_id = p.policy_id
        AND pa.witness_type = rw.witness_type
)
SELECT
    object_id,
    root_id,
    policy_id,
    CASE
        WHEN witness_type IS NULL THEN 'no-live-witness'
        WHEN allowed_witness IS NULL THEN 'policy-excludes-witness'
        ELSE 'retained'
    END AS candidate_reason,
    COALESCE(witness_type, '-') AS prune_blocker
FROM candidate_scan
WHERE NOT (
    witness_type IS NOT NULL
    AND allowed_witness IS NOT NULL
)
ORDER BY policy_id, root_id, object_id;
