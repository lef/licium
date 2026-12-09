WITH claim AS (
    SELECT
        subject,
        attribute_or_relation,
        value_type,
        object_or_literal,
        max(CASE WHEN operation = 'retract-attestation' THEN 1 ELSE 0 END) AS any_retract
    FROM logical_record
    WHERE fixture_group = 'employment-claim'
    GROUP BY subject, attribute_or_relation, value_type, object_or_literal
), models(model) AS (
    VALUES ('pair'), ('tuple')
)
SELECT
    models.model,
    'F6',
    claim.subject,
    claim.attribute_or_relation,
    claim.value_type,
    claim.object_or_literal,
    CASE WHEN claim.any_retract = 1 THEN 'inactive' ELSE 'active' END,
    CASE WHEN claim.any_retract = 1 THEN 0 ELSE 2 END
FROM models
CROSS JOIN claim
ORDER BY models.model, claim.subject, claim.attribute_or_relation, claim.object_or_literal;
