SELECT root_id, COUNT(*) AS object_count
FROM e73r_canonical_object
WHERE root_id <> 'r-forgotten'
GROUP BY root_id
ORDER BY root_id;
