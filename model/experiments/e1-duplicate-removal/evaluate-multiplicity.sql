SELECT id, value, count(*) AS multiplicity
FROM pairs
GROUP BY id, value
ORDER BY id, value;

