SELECT
    'dangling-ref',
    reference_profile.id,
    reference_profile.value
FROM reference_profile
LEFT JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
  ON known_ids.id = reference_profile.value
WHERE reference_profile.kind = 'ref'
  AND known_ids.id IS NULL
ORDER BY reference_profile.id, reference_profile.value;

