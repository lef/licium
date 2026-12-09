-- Sort key: id, value, source_ref.
SELECT pairs.id, pairs.value, provenance.source_ref
FROM pairs
JOIN selection_profile
  ON selection_profile.id = pairs.id
 AND selection_profile.value = pairs.value
 AND selection_profile.selected = 1
JOIN provenance
  ON provenance.id = pairs.id
 AND provenance.value = pairs.value
ORDER BY pairs.id, pairs.value, provenance.source_ref;

