WITH requests AS (
    SELECT k.subject_id AS request_id,s.object_value AS semantics_ref,d.object_value AS definition_ref,
           g.object_value AS source_graph_ref,b.object_value AS binding_graph_ref
    FROM edge k
    JOIN edge s ON s.graph_id=k.graph_id AND s.subject_id=k.subject_id AND s.predicate='semantics-ref'
    JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    JOIN edge g ON g.graph_id=k.graph_id AND g.subject_id=k.subject_id AND g.predicate='source-graph-ref'
    JOIN edge b ON b.graph_id=k.graph_id AND b.subject_id=k.subject_id AND b.predicate='binding-graph-ref'
    WHERE k.graph_id='evaluations-e51r' AND k.predicate='kind' AND k.object_value='evaluation-request'
), executors AS (
    SELECT object_value AS executor_label FROM edge
    WHERE graph_id='semantics-e51r' AND subject_id='sem-graph-transform-v1' AND predicate='executor-label'
), normalized AS (
    SELECT r.request_id,e.executor_label,
           r.semantics_ref||'|'||r.definition_ref||'|'||r.source_graph_ref||'|'||r.binding_graph_ref AS result_key
    FROM requests r CROSS JOIN executors e
), differences AS (
    SELECT l.request_id,count(CASE WHEN l.result_key<>p.result_key THEN 1 END) AS difference_count
    FROM normalized l JOIN normalized p ON p.request_id=l.request_id
    WHERE l.executor_label='local' AND p.executor_label='peer'
    GROUP BY l.request_id
)
SELECT request_id,difference_count FROM differences ORDER BY request_id;
