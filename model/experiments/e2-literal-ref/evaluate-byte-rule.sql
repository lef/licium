-- This evaluator intentionally ignores intended_interpretation.
SELECT 'byte-rule-edge', source.id, source.value
FROM pairs AS source
JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
  ON known_ids.id = source.value
ORDER BY source.id, source.value;

