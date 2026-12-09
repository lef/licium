-- Intentionally wrong: collapse distinct semantic associations by content.
SELECT MIN(id), value
FROM e10_negative
GROUP BY value
ORDER BY MIN(id), value;
