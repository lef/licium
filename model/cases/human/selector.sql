-- Prefixes are fixture semantics, not a proposed Selector language.
WITH selectors (view_name, prefix) AS (
    VALUES
        ('employment', 'employee:'),
        ('employment', 'department:'),
        ('employment', 'position:'),
        ('login', 'login:'),
        ('login', 'key:'),
        ('login', 'assurance:')
)
SELECT DISTINCT
    selectors.view_name,
    pairs.id,
    pairs.value
FROM pairs
JOIN selectors
  ON substr(pairs.value, 1, length(selectors.prefix)) = selectors.prefix
ORDER BY selectors.view_name, pairs.id, pairs.value;

