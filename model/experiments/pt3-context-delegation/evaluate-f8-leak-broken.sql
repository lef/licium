WITH models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    'family',
    logical_record.subject,
    logical_record.attribute_or_relation,
    logical_record.object_or_literal
FROM models
CROSS JOIN logical_record
WHERE logical_record.fixture_id = 'F8'
  AND logical_record.record_kind = 'relation'
  AND logical_record.subject = 'alice'
ORDER BY models.model, logical_record.attribute_or_relation,
         logical_record.object_or_literal;
