UPDATE e73r_policy_phase
SET release_window_open = 1
WHERE phase IN ('before', 'boundary');

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
