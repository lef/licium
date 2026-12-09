WITH requests AS (
    SELECT k.subject_id AS request_id,s.object_value AS semantics_ref,d.object_value AS definition_ref,
           g.object_value AS source_graph_ref,b.object_value AS binding_graph_ref
    FROM edge k
    JOIN edge s ON s.graph_id=k.graph_id AND s.subject_id=k.subject_id AND s.predicate='semantics-ref'
    JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    JOIN edge g ON g.graph_id=k.graph_id AND g.subject_id=k.subject_id AND g.predicate='source-graph-ref'
    JOIN edge b ON b.graph_id=k.graph_id AND b.subject_id=k.subject_id AND b.predicate='binding-graph-ref'
    WHERE k.graph_id='evaluations-e51r' AND k.predicate='kind'
)
SELECT request_id,
       CASE WHEN request_id='eval-conflict' THEN 'unbound' ELSE semantics_ref END,
       definition_ref,source_graph_ref,binding_graph_ref,'result:'||request_id
FROM requests ORDER BY request_id;
