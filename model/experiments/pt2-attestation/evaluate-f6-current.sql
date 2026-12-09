SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    type_id,
    object_value,
    current_state,
    support_count
FROM pt2_f6_current
ORDER BY model, fixture_id, subject_id, semantic_id, object_value;
