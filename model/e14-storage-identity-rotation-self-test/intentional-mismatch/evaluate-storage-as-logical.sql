-- Intentionally wrong: equate the stable logical reference with an absent storage object.
SELECT logical_label,
       CASE present WHEN 'present' THEN 'available' ELSE 'unavailable' END
FROM e14_negative_map
ORDER BY logical_label;
