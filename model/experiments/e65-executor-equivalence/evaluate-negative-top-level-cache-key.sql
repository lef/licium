SELECT e.subject_id,'hit','full-key-match' FROM edge e WHERE e.graph_id='executions' AND e.predicate='mode' AND e.object_value='cache' ORDER BY e.subject_id;
