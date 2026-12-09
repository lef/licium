SELECT 'meta:'||d.subject_id,'definition-validation','dependency-ref',d.object_value FROM edge d WHERE d.graph_id='definitions' AND d.predicate='dependency-ref' ORDER BY d.subject_id;
