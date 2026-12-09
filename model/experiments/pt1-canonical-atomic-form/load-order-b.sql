INSERT INTO logical_record (
    effective_interval,
    operation,
    source,
    value_type,
    object_or_literal,
    attribute_or_relation,
    subject,
    record_kind,
    fixture_group,
    fixture_id
)
SELECT
    effective_interval,
    operation,
    source,
    value_type,
    object_or_literal,
    attribute_or_relation,
    subject,
    record_kind,
    fixture_group,
    fixture_id
FROM logical_import
ORDER BY fixture_id DESC, fixture_group DESC, record_kind DESC, source DESC, operation DESC;
