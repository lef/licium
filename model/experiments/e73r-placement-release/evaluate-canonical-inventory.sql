SELECT root_id, COUNT(*) AS object_count
FROM e73r_canonical_object
GROUP BY root_id
ORDER BY root_id;
