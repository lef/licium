-- This view does not create a durable directory entry for the runtime.
WITH selectors (prefix) AS (
    VALUES
        ('image:'),
        ('attestation:'),
        ('runtime-key:'),
        ('agent-session:'),
        ('delegation:'),
        ('purpose:')
)
SELECT DISTINCT
    'tool-invocation',
    pairs.id,
    pairs.value
FROM pairs
JOIN selectors
  ON substr(pairs.value, 1, length(selectors.prefix)) = selectors.prefix
ORDER BY pairs.id, pairs.value;

