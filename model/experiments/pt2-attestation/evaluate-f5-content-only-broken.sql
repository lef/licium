WITH chosen AS (
    SELECT
        fixture_id,
        subject,
        attribute_or_relation,
        object_or_literal,
        min(source) AS source
    FROM logical_record
    WHERE fixture_id = 'F5'
      AND operation IN ('assert', 'replay')
    GROUP BY fixture_id, subject, attribute_or_relation, object_or_literal
), models(model) AS (
    VALUES ('pair'), ('tuple')
)
SELECT
    models.model,
    chosen.fixture_id,
    chosen.subject,
    chosen.attribute_or_relation,
    chosen.object_or_literal,
    chosen.source
FROM models
CROSS JOIN chosen
ORDER BY models.model, chosen.fixture_id, chosen.subject,
         chosen.attribute_or_relation, chosen.object_or_literal;
