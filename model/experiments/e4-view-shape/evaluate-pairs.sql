-- Sort key: id, value.
SELECT pairs.id, pairs.value
FROM pairs
JOIN selection_profile
  ON selection_profile.id = pairs.id
 AND selection_profile.value = pairs.value
 AND selection_profile.selected = 1
ORDER BY pairs.id, pairs.value;

