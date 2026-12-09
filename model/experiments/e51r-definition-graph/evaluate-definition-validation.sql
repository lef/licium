WITH request AS (
    SELECT k.subject_id AS request_id,d.object_value AS validator_definition_ref,g.object_value AS source_graph_ref
    FROM edge k
    JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    JOIN edge g ON g.graph_id=k.graph_id AND g.subject_id=k.subject_id AND g.predicate='source-graph-ref'
    WHERE k.graph_id='evaluations-e51r' AND k.subject_id='eval-validate-definition'
      AND k.predicate='kind' AND k.object_value='evaluation-request'
), validator AS (
    SELECT r.*,c.object_value AS validator_constraint_ref
    FROM request r
    JOIN edge c ON c.graph_id='definitions-e51r' AND c.subject_id=r.validator_definition_ref AND c.predicate='constraint'
), target AS (
    SELECT r.request_id,r.validator_constraint_ref,t.object_value AS definition_ref
    FROM validator r JOIN edge t ON t.graph_id=r.source_graph_ref AND t.subject_id=r.source_graph_ref AND t.predicate='evaluation-target'
), dependencies AS (
    SELECT t.request_id,t.definition_ref,d.object_value AS dependency_ref
    FROM target t JOIN edge d ON d.graph_id='definitions-e51r' AND d.subject_id=t.definition_ref
    WHERE d.predicate IN ('constraint','result-template')
), unresolved AS (
    SELECT d.request_id,count(*) AS unresolved_count
    FROM dependencies d LEFT JOIN edge k ON k.graph_id='definitions-e51r' AND k.subject_id=d.dependency_ref AND k.predicate='kind'
    WHERE k.subject_id IS NULL GROUP BY d.request_id
), privileged AS (
    SELECT count(*) AS privileged_count FROM edge
    WHERE lower(predicate) IN ('meta','meta-level','level-0','level-1','level-2')
       OR lower(object_value) IN ('meta-level','level-0','level-1','level-2')
)
SELECT t.request_id,t.definition_ref,
       CASE WHEN t.validator_constraint_ref='constraint-known-reference' AND coalesce(u.unresolved_count,0)=0 THEN 'complete' ELSE 'invalid' END,
       coalesce(u.unresolved_count,0),p.privileged_count
FROM target t LEFT JOIN unresolved u ON u.request_id=t.request_id CROSS JOIN privileged p
ORDER BY t.request_id;
