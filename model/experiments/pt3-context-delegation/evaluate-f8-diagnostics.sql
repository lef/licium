WITH requested(context_id) AS (VALUES ('caller-company')),
models(model) AS (VALUES ('pair'), ('tuple'))
SELECT
    models.model,
    requested.context_id,
    'unknown-context'
FROM requested
CROSS JOIN models
WHERE NOT EXISTS (
    SELECT 1
    FROM pt3_f8_selectors
    WHERE pt3_f8_selectors.model = models.model
      AND pt3_f8_selectors.context_id = requested.context_id
)
ORDER BY models.model, requested.context_id;
