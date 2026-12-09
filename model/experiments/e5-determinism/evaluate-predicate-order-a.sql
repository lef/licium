SELECT DISTINCT pairs.value
FROM pairs
JOIN selection_profile
  ON selection_profile.id = pairs.id
 AND selection_profile.value = pairs.value
WHERE selection_profile.selected = 1
  AND pairs.value <> 'sentinel:unselected'
ORDER BY pairs.value;

