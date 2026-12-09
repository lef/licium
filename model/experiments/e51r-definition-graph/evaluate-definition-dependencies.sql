SELECT subject_id,
       CASE predicate WHEN 'constraint' THEN 'constraint' ELSE 'result-template' END,
       object_value
FROM edge
WHERE graph_id='definitions-e51r' AND predicate IN ('constraint','result-template')
ORDER BY subject_id,predicate,object_value;
