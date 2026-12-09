SELECT CASE
    WHEN resolved = 0 OR conflict = 1 THEN 'invalid'
    WHEN dangling = 1 OR cutoff = 1 THEN 'partial'
    ELSE 'complete'
END AS status
FROM traversal_signals CROSS JOIN profile_signals;
