SELECT r.subject_id,r.object_value,'resolved','handler-present' FROM edge r WHERE r.graph_id='requirements' AND r.predicate='requires' ORDER BY r.subject_id,r.object_value;
