SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    object_value,
    source_id,
    source_state,
    assert_count,
    retract_count
FROM pt2_f5_provenance
ORDER BY model, fixture_id, subject_id, semantic_id, object_value, source_id;
