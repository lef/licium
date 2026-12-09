WITH grant AS (
    SELECT
        fixture_group AS grant_id,
        max(CASE WHEN attribute_or_relation = 'principal'
                 THEN object_or_literal END) AS principal_id
    FROM logical_record
    WHERE fixture_id = 'F9'
    GROUP BY fixture_group
), models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    grant.grant_id,
    grant.principal_id,
    grant.principal_id
FROM models
CROSS JOIN grant
ORDER BY models.model, grant.grant_id;
