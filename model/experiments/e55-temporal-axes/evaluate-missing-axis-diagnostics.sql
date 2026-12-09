WITH requests AS (SELECT DISTINCT subject_id case_id FROM edge WHERE graph_id='diagnostic-requests')
SELECT r.case_id,
 CASE WHEN c.subject_id IS NULL THEN 'knowledge-cut'
      WHEN d.subject_id IS NULL THEN 'trust-definition'
      WHEN t.subject_id IS NULL THEN 'evaluation-time-binding'
      ELSE 'evaluation-time-authority' END,
 CASE WHEN d.subject_id IS NULL THEN 'unavailable' ELSE 'indeterminate' END
FROM requests r
LEFT JOIN edge c ON c.graph_id='diagnostic-requests' AND c.subject_id=r.case_id AND c.predicate='cut-ref'
LEFT JOIN edge d ON d.graph_id='diagnostic-requests' AND d.subject_id=r.case_id AND d.predicate='definition-ref'
LEFT JOIN edge t ON t.graph_id='diagnostic-requests' AND t.subject_id=r.case_id AND t.predicate='time-binding-ref'
LEFT JOIN edge a ON a.graph_id='time-bindings' AND a.subject_id=t.object_value AND a.predicate='authority'
LEFT JOIN edge ad ON ad.graph_id='time-authorities' AND ad.subject_id=a.object_value AND ad.predicate='disposition' AND ad.object_value='trusted'
WHERE c.subject_id IS NULL OR d.subject_id IS NULL OR t.subject_id IS NULL OR ad.subject_id IS NULL
ORDER BY r.case_id;
