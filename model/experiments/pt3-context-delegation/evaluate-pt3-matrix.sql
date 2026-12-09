SELECT
    model,
    stable_grant_id_count,
    grant_revision_storage_id_count,
    reified_grant_count,
    grant_field_record_count,
    stable_selector_id_count,
    selector_revision_storage_id_count,
    structured_value_decode_count
FROM pt3_comparison_matrix
ORDER BY model;
