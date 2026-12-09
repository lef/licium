WITH models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    'caller-company',
    logical_record.subject,
    logical_record.attribute_or_relation,
    logical_record.object_or_literal
FROM models
CROSS JOIN logical_record
WHERE logical_record.fixture_id = 'F8'
  AND logical_record.attribute_or_relation = 'employed-by'
ORDER BY models.model, logical_record.subject, logical_record.object_or_literal;
