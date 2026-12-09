SELECT
    subject_id,
    semantic_id,
    object_value,
    source_id,
    source_state,
    assert_count,
    retract_count
FROM pt4_source_attestations
ORDER BY subject_id, semantic_id, object_value, source_id;
