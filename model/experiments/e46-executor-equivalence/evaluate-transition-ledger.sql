SELECT executor, step, action, root, result FROM l.transition_log
UNION ALL
SELECT executor, step, action, root, result FROM p.transition_log
ORDER BY executor, step;

