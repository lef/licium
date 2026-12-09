WITH grant AS (
    SELECT
        subject AS actor_id,
        max(CASE WHEN attribute_or_relation = 'principal'
                 THEN object_or_literal END) AS principal_id
    FROM logical_record
    WHERE fixture_id = 'F9'
    GROUP BY subject
), models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    grant.actor_id,
    grant.principal_id,
    '*',
    '*',
    '*',
    'always'
FROM models
CROSS JOIN grant
ORDER BY models.model, grant.actor_id;
