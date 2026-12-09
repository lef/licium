SELECT r.subject_id,'complete',0 FROM (SELECT DISTINCT subject_id FROM edge WHERE graph_id='requirements') r ORDER BY r.subject_id;
