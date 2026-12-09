DELETE FROM pairs
WHERE id = 'duplicate-set'
  AND value = 'alpha';

SELECT id, value, count(*) AS remaining
FROM pairs
GROUP BY id, value
ORDER BY id, value;

