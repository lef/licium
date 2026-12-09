SELECT DISTINCT pairs.value
FROM pairs
JOIN selection_profile
  ON selection_profile.id = pairs.id
 AND selection_profile.value = pairs.value
WHERE pairs.value <> 'sentinel:unselected'
  AND selection_profile.selected = 1
ORDER BY pairs.value;

