SELECT 'v1-exact-bytes',
       CASE WHEN p.present = 'present' AND n.pinned = 'yes' THEN 'available' ELSE 'unavailable' END,
       CASE WHEN p.present = 'present' AND n.pinned = 'yes' THEN 'old-object-pinned' ELSE 'old-object-not-pinned' END
FROM e14_present AS p
JOIN e14_pin AS n ON n.storage_label = p.storage_label
WHERE p.storage_label = 'storage-v1'
ORDER BY 1;
