UPDATE e73r_publication
SET publication_state = 'accepted'
WHERE publication_id = 'publication-1';

SELECT phase, root_id, decision, blocker
FROM e73r_placement_decisions
ORDER BY phase, root_id;
