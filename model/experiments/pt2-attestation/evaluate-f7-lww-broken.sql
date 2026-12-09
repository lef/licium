WITH winner AS (
    SELECT
        fixture_id,
        subject,
        attribute_or_relation,
        value_type,
        max(object_or_literal) AS object_or_literal
    FROM logical_record
    WHERE fixture_id = 'F7'
      AND operation = 'assert'
    GROUP BY fixture_id, subject, attribute_or_relation, value_type
), winning_source AS (
    SELECT
        winner.fixture_id,
        winner.subject,
        winner.attribute_or_relation,
        winner.value_type,
        winner.object_or_literal,
        min(logical_record.source) AS source
    FROM winner
    JOIN logical_record
      ON logical_record.fixture_id = winner.fixture_id
     AND logical_record.subject = winner.subject
     AND logical_record.attribute_or_relation = winner.attribute_or_relation
     AND logical_record.value_type = winner.value_type
     AND logical_record.object_or_literal = winner.object_or_literal
    GROUP BY winner.fixture_id, winner.subject, winner.attribute_or_relation,
             winner.value_type, winner.object_or_literal
), models(model) AS (
    VALUES ('pair'), ('tuple')
)
SELECT
    models.model,
    winning_source.fixture_id,
    winning_source.subject,
    winning_source.attribute_or_relation,
    winning_source.value_type,
    winning_source.object_or_literal,
    winning_source.source
FROM models
CROSS JOIN winning_source
ORDER BY models.model, winning_source.fixture_id, winning_source.subject,
         winning_source.attribute_or_relation, winning_source.object_or_literal;
