CREATE VIEW pt2_comparison_matrix AS
SELECT
    'pair' AS model,
    (SELECT count(*)
     FROM pair_store
     WHERE json_extract(object_value, '$.kind') = 'fact') AS fact_storage_object_count,
    (SELECT count(DISTINCT object_key)
     FROM pair_store
     WHERE json_extract(object_value, '$.kind') = 'attestation') AS semantic_attestation_id_count,
    (SELECT count(DISTINCT object_key)
     FROM pair_store
     WHERE json_extract(object_value, '$.kind') = 'attestation') AS reified_attestation_count,
    (SELECT count(*)
     FROM pair_store
     WHERE json_extract(object_value, '$.kind') = 'attestation') AS immutable_state_row_count,
    (SELECT count(*) FROM pair_store) AS total_physical_row_count,
    (SELECT count(*)
     FROM logical_record
     WHERE fixture_id IN ('F5', 'F6', 'F7')) AS logical_input_count
UNION ALL
SELECT
    'tuple' AS model,
    0 AS fact_storage_object_count,
    0 AS semantic_attestation_id_count,
    0 AS reified_attestation_count,
    (SELECT count(*) FROM tuple_assertion_state) AS immutable_state_row_count,
    (SELECT count(*) FROM tuple_assertion_state) AS total_physical_row_count,
    (SELECT count(*)
     FROM logical_record
     WHERE fixture_id IN ('F5', 'F6', 'F7')) AS logical_input_count;
