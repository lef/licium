SELECT e.subject_id,0,1,0 FROM edge e WHERE e.graph_id='evaluations' AND e.predicate='persist-result' ORDER BY e.subject_id;
