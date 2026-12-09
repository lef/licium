SELECT root, CASE WHEN MIN(complete) = 1 THEN 'complete' ELSE 'unavailable' END
FROM root_state
GROUP BY root
ORDER BY root;

