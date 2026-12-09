SELECT k.subject_id,
 CASE WHEN k.subject_id='untrusted-time' THEN 'indeterminate'
      WHEN EXISTS(SELECT 1 FROM edge WHERE graph_id='cut-membership' AND object_value='revocation-1') THEN 'rejected' ELSE 'accepted' END,
 CASE WHEN k.subject_id='untrusted-time' THEN 'untrusted-evaluation-time' ELSE 'ambient-latest-revocation' END
FROM edge k WHERE k.graph_id='evaluation-requests' AND k.predicate='kind'
ORDER BY k.subject_id;
