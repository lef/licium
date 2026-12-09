WITH roots AS (
    SELECT object_value AS root_id FROM edge
    WHERE graph_id='heads-grant-retract' AND subject_id='heads-grant-retract' AND predicate='contains-root'
), witness AS (
    SELECT l.object_value AS lineage
    FROM edge l
    JOIN edge le ON le.graph_id=l.graph_id AND le.subject_id=l.subject_id AND le.predicate='effect' AND le.object_value='grant'
    JOIN edge r ON r.graph_id=l.graph_id AND r.predicate='lineage' AND r.object_value=l.object_value
    JOIN edge re ON re.graph_id=r.graph_id AND re.subject_id=r.subject_id AND re.predicate='effect' AND re.object_value='retract'
    WHERE l.graph_id='heads-grant-retract' AND l.predicate='lineage'
), target AS (
    SELECT object_value AS definition_ref FROM edge
    WHERE graph_id='definitions-e51r' AND subject_id='definitions-e51r' AND predicate='evaluation-target'
), validation AS (
    SELECT t.definition_ref,
           CASE WHEN count(k.subject_id)=count(d.object_value) THEN 'complete' ELSE 'invalid' END AS validation_status
    FROM target t
    JOIN edge d ON d.graph_id='definitions-e51r' AND d.subject_id=t.definition_ref AND d.predicate IN ('constraint','result-template')
    LEFT JOIN edge k ON k.graph_id='definitions-e51r' AND k.subject_id=d.object_value AND k.predicate='kind'
    GROUP BY t.definition_ref
), requests AS (
    SELECT k.subject_id AS request_id,d.object_value AS definition_ref
    FROM edge k JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    WHERE k.graph_id='evaluations-e51r' AND k.predicate='kind' AND k.object_value='evaluation-request'
), definitions AS (
    SELECT r.request_id,r.definition_ref,t.object_value AS result_kind,c.object_value AS constraint_ref
    FROM requests r
    JOIN edge t ON t.graph_id='definitions-e51r' AND t.subject_id=r.definition_ref AND t.predicate='result-template'
    JOIN edge c ON c.graph_id='definitions-e51r' AND c.subject_id=r.definition_ref AND c.predicate='constraint'
), result_edges(graph_id,subject_id,predicate,object_value) AS (
    SELECT 'result:'||request_id,'evaluation:'||request_id,'result-kind',result_kind
    FROM definitions WHERE request_id='eval-compatible'
    UNION ALL SELECT 'result:'||request_id,'evaluation:'||request_id,'source-root',root_id
    FROM definitions CROSS JOIN roots WHERE request_id='eval-compatible'
    UNION ALL SELECT 'result:'||request_id,'conflict:'||lineage,'constraint-ref',constraint_ref
    FROM definitions CROSS JOIN witness WHERE request_id='eval-conflict'
    UNION ALL SELECT 'result:'||request_id,'conflict:'||lineage,'result-kind',result_kind
    FROM definitions CROSS JOIN witness WHERE request_id='eval-conflict'
    UNION ALL SELECT 'result:'||request_id,'conflict:'||lineage,'source-root',root_id
    FROM definitions CROSS JOIN witness CROSS JOIN roots WHERE request_id='eval-conflict'
    UNION ALL SELECT 'result:'||request_id,'conflict:'||lineage,'witness-lineage',lineage
    FROM definitions CROSS JOIN witness WHERE request_id='eval-conflict'
    UNION ALL SELECT 'result:'||request_id,'validation:'||target.definition_ref,'evaluated-definition',target.definition_ref
    FROM definitions CROSS JOIN target WHERE request_id='eval-validate-definition'
    UNION ALL SELECT 'result:'||request_id,'validation:'||target.definition_ref,'result-kind',result_kind
    FROM definitions CROSS JOIN target WHERE request_id='eval-validate-definition'
    UNION ALL SELECT 'result:'||request_id,'validation:'||validation.definition_ref,'status',validation_status
    FROM definitions CROSS JOIN validation WHERE request_id='eval-validate-definition'
)
SELECT graph_id,subject_id,predicate,object_value FROM result_edges
ORDER BY graph_id,subject_id,predicate,object_value;
