-- Intentionally wrong: omit an association required by the pinned checkpoint.
SELECT id, value
FROM e11_negative_state
WHERE retained = 'yes'
ORDER BY id, value;
