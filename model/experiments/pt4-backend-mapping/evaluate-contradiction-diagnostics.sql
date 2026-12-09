SELECT
    subject_id,
    semantic_id,
    constraint_kind,
    candidate_count,
    candidate_set
FROM pt4_contradiction_diagnostics
ORDER BY subject_id, semantic_id;
