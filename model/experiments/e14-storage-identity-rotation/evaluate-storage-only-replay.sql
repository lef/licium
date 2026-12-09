SELECT p.storage_label,
       CASE p.present WHEN 'present' THEN 'available' ELSE 'unavailable' END
FROM e14_present AS p
WHERE p.storage_label = 'storage-v1'
ORDER BY p.storage_label;
