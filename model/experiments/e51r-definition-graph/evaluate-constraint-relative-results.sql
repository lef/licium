WITH requests AS (
    SELECT k.subject_id AS request_id,d.object_value AS definition_ref,g.object_value AS source_graph_ref
    FROM edge k
    JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
    JOIN edge g ON g.graph_id=k.graph_id AND g.subject_id=k.subject_id AND g.predicate='source-graph-ref'
    WHERE k.graph_id='evaluations-e51r' AND k.predicate='kind' AND k.object_value='evaluation-request'
      AND g.object_value='heads-grant-retract'
), definitions AS (
    SELECT r.*,c.object_value AS constraint_ref,t.object_value AS result_kind
    FROM requests r
    JOIN edge c ON c.graph_id='definitions-e51r' AND c.subject_id=r.definition_ref AND c.predicate='constraint'
    JOIN edge t ON t.graph_id='definitions-e51r' AND t.subject_id=r.definition_ref AND t.predicate='result-template'
), facts AS (
    SELECT f.subject_id AS fact_id,
           max(CASE WHEN f.predicate='effect' THEN f.object_value END) AS effect,
           max(CASE WHEN f.predicate='lineage' THEN f.object_value END) AS lineage
    FROM edge f
    WHERE f.graph_id='heads-grant-retract' AND f.subject_id LIKE 'fact-%'
    GROUP BY f.subject_id
), witnesses AS (
    SELECT d.request_id,l.lineage
    FROM definitions d
    JOIN edge le ON le.graph_id='definitions-e51r' AND le.subject_id=d.constraint_ref AND le.predicate='left-effect'
    JOIN edge re ON re.graph_id='definitions-e51r' AND re.subject_id=d.constraint_ref AND re.predicate='right-effect'
    JOIN edge sl ON sl.graph_id='definitions-e51r' AND sl.subject_id=d.constraint_ref AND sl.predicate='requires-same-lineage' AND sl.object_value='true'
    JOIN facts l ON l.effect=le.object_value
    JOIN facts r ON r.effect=re.object_value AND r.lineage=l.lineage
), counts AS (
    SELECT d.request_id,d.source_graph_ref,d.definition_ref,d.result_kind,count(w.lineage) AS witness_count
    FROM definitions d LEFT JOIN witnesses w ON w.request_id=d.request_id
    GROUP BY d.request_id,d.source_graph_ref,d.definition_ref,d.result_kind
)
SELECT request_id,source_graph_ref,definition_ref,
       CASE WHEN witness_count>0 THEN 'conflict' ELSE 'complete' END,
       result_kind,witness_count
FROM counts
ORDER BY request_id;
