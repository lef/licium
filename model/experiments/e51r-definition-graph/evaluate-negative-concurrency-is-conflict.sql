WITH requests AS (
    SELECT k.subject_id AS request_id,d.object_value AS definition_ref,g.object_value AS source_graph_ref,
           t.object_value AS result_kind
    FROM edge k
    JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    JOIN edge g ON g.graph_id=k.graph_id AND g.subject_id=k.subject_id AND g.predicate='source-graph-ref'
    JOIN edge t ON t.graph_id='definitions-e51r' AND t.subject_id=d.object_value AND t.predicate='result-template'
    WHERE k.graph_id='evaluations-e51r' AND k.predicate='kind' AND g.object_value='heads-grant-retract'
)
SELECT request_id,source_graph_ref,definition_ref,'conflict',result_kind,1
FROM requests ORDER BY request_id;
