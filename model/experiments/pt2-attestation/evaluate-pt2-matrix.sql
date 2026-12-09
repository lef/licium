SELECT
    model,
    fact_storage_object_count,
    semantic_attestation_id_count,
    reified_attestation_count,
    immutable_state_row_count,
    total_physical_row_count,
    logical_input_count
FROM pt2_comparison_matrix
ORDER BY model;
