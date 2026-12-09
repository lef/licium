SELECT id, value, source_id, SUM(delta) AS active_count
FROM same_source_count_events
GROUP BY id, value, source_id
HAVING SUM(delta) > 0
ORDER BY id, value, source_id;
