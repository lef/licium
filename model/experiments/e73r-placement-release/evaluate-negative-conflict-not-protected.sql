UPDATE e73r_conflict
SET conflict_state = 'resolved'
WHERE conflict_id = 'conflict-1';

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
