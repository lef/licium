WITH requests AS (
 SELECT k.subject_id request_id,d.object_value definition_ref,t.object_value time_ref,c.object_value cut_ref
 FROM edge k
 JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
 JOIN edge t ON t.graph_id=k.graph_id AND t.subject_id=k.subject_id AND t.predicate='time-binding-ref'
 JOIN edge c ON c.graph_id=k.graph_id AND c.subject_id=k.subject_id AND c.predicate='cut-ref'
 WHERE k.graph_id='evaluation-requests' AND k.predicate='kind'
), inputs AS (
 SELECT r.*,CAST(tv.object_value AS INTEGER) evaluation_time,ta.object_value time_authority,
        td.object_value revocation_mode,
        EXISTS(SELECT 1 FROM edge cm WHERE cm.graph_id='cut-membership' AND cm.subject_id=r.cut_ref AND cm.predicate='contains' AND cm.object_value='revocation-1') has_revocation,
        CAST(re.object_value AS INTEGER) effective_time
 FROM requests r
 JOIN edge tv ON tv.graph_id='time-bindings' AND tv.subject_id=r.time_ref AND tv.predicate='value'
 JOIN edge tr ON tr.graph_id='time-bindings' AND tr.subject_id=r.time_ref AND tr.predicate='authority'
 JOIN edge ta ON ta.graph_id='time-authorities' AND ta.subject_id=tr.object_value AND ta.predicate='disposition'
 JOIN edge td ON td.graph_id='trust-definitions' AND td.subject_id=r.definition_ref AND td.predicate='revocation-mode'
 JOIN edge re ON re.graph_id='evidence' AND re.subject_id='revocation-1' AND re.predicate='claimed-effective-value'
)
SELECT request_id,
 CASE WHEN time_authority<>'trusted' THEN 'indeterminate'
      WHEN has_revocation=0 THEN 'accepted'
      WHEN revocation_mode='compromise' THEN 'rejected'
      WHEN evaluation_time>=effective_time THEN 'rejected' ELSE 'accepted' END,
 CASE WHEN time_authority<>'trusted' THEN 'untrusted-evaluation-time'
      WHEN has_revocation=0 THEN 'no-revocation-in-cut'
      WHEN revocation_mode='compromise' THEN 'compromise-retroactive'
      WHEN evaluation_time>=effective_time THEN 'after-effective-time' ELSE 'before-effective-time' END
FROM inputs ORDER BY request_id;
