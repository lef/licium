SELECT m.logical_label,
       CASE p.present WHEN 'present' THEN 'available' ELSE 'unavailable' END
FROM e14_logical_map AS m
LEFT JOIN e14_present AS p ON p.storage_label = m.current_storage_label
ORDER BY m.logical_label;
