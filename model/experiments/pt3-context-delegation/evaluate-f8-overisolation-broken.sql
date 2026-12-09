WITH mutated_selector AS (
    SELECT *
    FROM context_definition
    WHERE NOT (context_id = 'family' AND required_relation = 'parent-of')
), missing AS (
    SELECT definition.context_id, definition.required_relation
    FROM context_definition AS definition
    WHERE definition.context_id = 'family'
      AND NOT EXISTS (
          SELECT 1
          FROM mutated_selector
          WHERE mutated_selector.context_id = definition.context_id
            AND mutated_selector.required_relation = definition.required_relation
      )
), models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    missing.context_id,
    'missing-required-relation',
    missing.required_relation
FROM models
CROSS JOIN missing
ORDER BY models.model, missing.context_id, missing.required_relation;
