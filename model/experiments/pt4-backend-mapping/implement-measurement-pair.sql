CREATE VIEW pt4_measurement AS
SELECT
    'pair' AS backend,
    (SELECT count(*) FROM pair_primary) AS primary_record_count,
    (SELECT count(*) FROM pair_subject_index) +
    (SELECT count(*) FROM pair_predicate_index) +
    (SELECT count(*) FROM pair_object_index) +
    (SELECT count(*) FROM pair_source_index) +
    (SELECT count(*) FROM pair_grant_index) AS derived_index_record_count,
    (SELECT count(DISTINCT object_key)
     FROM pair_primary
     WHERE json_extract(object_value, '$.kind') = 'attestation-state') +
    (SELECT count(DISTINCT json_extract(object_value, '$.grant_id'))
     FROM pair_primary
     WHERE json_extract(object_value, '$.kind') = 'grant-field') +
    (SELECT count(DISTINCT json_extract(object_value, '$.selector_id'))
     FROM pair_primary
     WHERE json_extract(object_value, '$.kind') = 'context-selector') AS semantic_id_count,
    (SELECT count(*) FROM pair_claim) +
    (SELECT count(DISTINCT json_extract(object_value, '$.revision_id'))
     FROM pair_primary
     WHERE json_extract(object_value, '$.kind') = 'context-selector') +
    (SELECT count(DISTINCT revision_storage_id)
     FROM pt4_grant_envelope) AS storage_only_id_count,
    (SELECT count(*) FROM pair_primary) AS canonical_object_write_count,
    (SELECT count(*) FROM pair_subject_index) +
    (SELECT count(*) FROM pair_predicate_index) +
    (SELECT count(*) FROM pair_object_index) +
    (SELECT count(*) FROM pair_source_index) +
    (SELECT count(*) FROM pair_grant_index) AS derived_index_write_count,
    (SELECT count(*) FROM logical_record
     WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9')) +
    (SELECT count(*) FROM context_definition) AS logical_operation_count;

CREATE VIEW pt4_checkpoint_export AS
SELECT
    'A' AS record_kind,
    claim.subject_id || '|' || claim.semantic_id || '|' || claim.type_id || '|' ||
    claim.object_value || '|' || state.source_id AS record_key,
    CAST(state.added AS TEXT) AS record_value
FROM pair_attestation_state AS state
JOIN pair_claim AS claim USING (claim_key)
UNION ALL
SELECT
    'C',
    json_extract(object_value, '$.context') || '|' ||
    json_extract(object_value, '$.selector_id') || '|' ||
    json_extract(object_value, '$.revision_id'),
    json_extract(object_value, '$.anchor') || '|' ||
    json_extract(object_value, '$.relation') || '|' ||
    json_extract(object_value, '$.source') || '|' ||
    json_extract(object_value, '$.requirement')
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'context-selector'
UNION ALL
SELECT
    'G',
    json_extract(object_value, '$.grant_id') || '|' ||
    json_extract(object_value, '$.field') || '|' ||
    json_extract(object_value, '$.value'),
    json_extract(object_value, '$.actor') || '|' ||
    json_extract(object_value, '$.type') || '|' ||
    json_extract(object_value, '$.source') || '|' ||
    json_extract(object_value, '$.interval')
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'grant-field'
UNION ALL
SELECT 'R', 'current', json_extract(object_value, '$.root')
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'root-ref';
