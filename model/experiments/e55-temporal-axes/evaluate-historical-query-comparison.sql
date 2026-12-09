WITH results AS (
 SELECT k.subject_id request_id,t.object_value time_ref,q.object_value query_kind,c.object_value cut_ref,
        CASE WHEN EXISTS(SELECT 1 FROM edge cm WHERE cm.graph_id='cut-membership' AND cm.subject_id=c.object_value AND cm.predicate='contains' AND cm.object_value='revocation-1')
             THEN 'rejected' ELSE 'accepted' END status
 FROM edge k
 JOIN edge t ON t.graph_id=k.graph_id AND t.subject_id=k.subject_id AND t.predicate='time-binding-ref'
 JOIN edge q ON q.graph_id=k.graph_id AND q.subject_id=k.subject_id AND q.predicate='query-kind'
 JOIN edge c ON c.graph_id=k.graph_id AND c.subject_id=k.subject_id AND c.predicate='cut-ref'
 JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
 JOIN edge m ON m.graph_id='trust-definitions' AND m.subject_id=d.object_value AND m.predicate='revocation-mode' AND m.object_value='compromise'
 WHERE k.graph_id='evaluation-requests' AND k.subject_id IN ('as-known-then','retrospective') AND k.predicate='kind'
)
SELECT time_ref,query_kind,cut_ref,status FROM results ORDER BY time_ref,query_kind,cut_ref;
