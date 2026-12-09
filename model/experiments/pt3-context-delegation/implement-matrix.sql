CREATE VIEW pt3_comparison_matrix AS
SELECT
    'pair' AS model,
    (SELECT count(DISTINCT object_key)
     FROM pt3_pair_store
     WHERE json_extract(object_value, '$.kind') = 'grant-field') AS stable_grant_id_count,
    (SELECT count(DISTINCT revision_storage_id)
     FROM pair_f9_envelope) AS grant_revision_storage_id_count,
    (SELECT count(DISTINCT grant_id)
     FROM pair_f9_envelope) AS reified_grant_count,
    (SELECT count(*)
     FROM pt3_pair_store
     WHERE json_extract(object_value, '$.kind') = 'grant-field') AS grant_field_record_count,
    (SELECT count(DISTINCT selector_id)
     FROM pair_f8_selectors) AS stable_selector_id_count,
    (SELECT count(DISTINCT selector_revision_id)
     FROM pair_f8_selectors) AS selector_revision_storage_id_count,
    (SELECT count(*)
     FROM pt3_pair_store
     WHERE json_extract(object_value, '$.kind') IN (
         'relation', 'context-selector', 'grant-field'
     )) AS structured_value_decode_count
UNION ALL
SELECT
    'tuple' AS model,
    (SELECT count(DISTINCT grant_id)
     FROM pt3_tuple_grant_field) AS stable_grant_id_count,
    (SELECT count(DISTINCT revision_storage_id)
     FROM tuple_f9_envelope) AS grant_revision_storage_id_count,
    (SELECT count(DISTINCT grant_id)
     FROM tuple_f9_envelope) AS reified_grant_count,
    (SELECT count(*)
     FROM pt3_tuple_grant_field) AS grant_field_record_count,
    (SELECT count(DISTINCT selector_id)
     FROM pt3_tuple_selector) AS stable_selector_id_count,
    (SELECT count(DISTINCT selector_revision_id)
     FROM pt3_tuple_selector) AS selector_revision_storage_id_count,
    0 AS structured_value_decode_count;
