INSERT INTO logical_record (
    fixture_id,
    fixture_group,
    record_kind,
    subject,
    attribute_or_relation,
    object_or_literal,
    value_type,
    source,
    operation,
    effective_interval
)
SELECT
    fixture_id,
    fixture_group,
    record_kind,
    subject,
    attribute_or_relation,
    object_or_literal,
    value_type,
    source,
    operation,
    effective_interval
FROM logical_import
ORDER BY fixture_id, fixture_group, record_kind, source, operation;
