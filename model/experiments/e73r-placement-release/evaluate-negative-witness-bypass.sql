UPDATE e73r_witness
SET witness_state = 'released'
WHERE witness_id = 'w-audit';

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
