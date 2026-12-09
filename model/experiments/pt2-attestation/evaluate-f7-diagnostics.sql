SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    constraint_kind,
    candidate_count,
    candidate_set
FROM pt2_f7_diagnostics
ORDER BY model, fixture_id, subject_id, semantic_id;
