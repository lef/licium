SELECT 'profile-edge-count', count(*)
FROM pairs AS source
JOIN intended_interpretation AS interpretation
  ON interpretation.id = source.id
 AND interpretation.value = source.value
 AND interpretation.kind = 'ref'
JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
  ON known_ids.id = source.value;

