SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    type_id,
    object_value,
    source_id
FROM pt2_f7_current
ORDER BY model, fixture_id, subject_id, semantic_id, object_value, source_id;
