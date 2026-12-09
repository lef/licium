-- Intentionally wrong: content equality destroys occurrence multiplicity.
SELECT id, value, COUNT(*)
FROM (SELECT DISTINCT id, value FROM e12_negative)
GROUP BY id, value
ORDER BY id, value;
