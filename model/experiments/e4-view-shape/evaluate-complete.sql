-- Sort key: record_kind, id, value.
WITH records (record_kind, id, value) AS (
    SELECT 'pair', pairs.id, pairs.value
    FROM pairs
    JOIN selection_profile
      ON selection_profile.id = pairs.id
     AND selection_profile.value = pairs.value
     AND selection_profile.selected = 1
    UNION ALL
    SELECT 'relation', reference_profile.id, reference_profile.value
    FROM reference_profile
    WHERE reference_profile.kind = 'ref'
    UNION ALL
    SELECT 'diagnostic', reference_profile.id, reference_profile.value
    FROM reference_profile
    LEFT JOIN (SELECT DISTINCT id FROM pairs) AS known_ids
      ON known_ids.id = reference_profile.value
    WHERE reference_profile.kind = 'ref'
      AND known_ids.id IS NULL
)
SELECT record_kind, id, value
FROM records
ORDER BY record_kind, id, value;

