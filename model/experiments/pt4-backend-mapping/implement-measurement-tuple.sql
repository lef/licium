CREATE VIEW pt4_measurement AS
SELECT
    'tuple' AS backend,
    (SELECT count(*) FROM tuple_assertion_state) +
    (SELECT count(*) FROM tuple_context_selector) +
    (SELECT count(*) FROM tuple_grant_field) +
    (SELECT count(*) FROM tuple_root_ref) AS primary_record_count,
    (SELECT count(*) FROM tuple_assertion_state) * 4 +
    (SELECT count(*) FROM tuple_grant_field) AS derived_index_record_count,
    (SELECT count(DISTINCT grant_id) FROM tuple_grant_field) +
    (SELECT count(DISTINCT selector_id) FROM tuple_context_selector) AS semantic_id_count,
    (SELECT count(DISTINCT selector_revision_id) FROM tuple_context_selector) +
    (SELECT count(DISTINCT revision_storage_id) FROM pt4_grant_envelope) AS storage_only_id_count,
    (SELECT count(*) FROM tuple_assertion_state) +
    (SELECT count(*) FROM tuple_context_selector) +
    (SELECT count(*) FROM tuple_grant_field) +
    (SELECT count(*) FROM tuple_root_ref) AS canonical_object_write_count,
    (SELECT count(*) FROM tuple_assertion_state) * 4 +
    (SELECT count(*) FROM tuple_grant_field) AS derived_index_write_count,
    (SELECT count(*) FROM logical_record
     WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9')) +
    (SELECT count(*) FROM context_definition) AS logical_operation_count;

CREATE VIEW pt4_checkpoint_export AS
SELECT
    'A' AS record_kind,
    subject_id || '|' || semantic_id || '|' || type_id || '|' ||
    object_value || '|' || source_id AS record_key,
    CAST(added AS TEXT) AS record_value
FROM tuple_assertion_state
UNION ALL
SELECT
    'C',
    context_id || '|' || selector_id || '|' || selector_revision_id,
    anchor || '|' || required_relation || '|' || selector_source || '|' || requirement
FROM tuple_context_selector
UNION ALL
SELECT
    'G',
    grant_id || '|' || field_id || '|' || field_value,
    actor_id || '|' || type_id || '|' || field_source || '|' || effective_interval
FROM tuple_grant_field
UNION ALL
SELECT 'R', ref_name, root_id
FROM tuple_root_ref;
