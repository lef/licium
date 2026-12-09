UPDATE e73r_archive
SET archive_state = 'verified'
WHERE root_id = 'r-unverified';

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
