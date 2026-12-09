UPDATE e73r_forget_event
SET event_state = 'rejected'
WHERE event_id = 'forget-root';

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
