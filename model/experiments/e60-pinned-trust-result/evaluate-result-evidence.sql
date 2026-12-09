SELECT r.object_value,'attestation',a.object_value FROM edge r JOIN edge a ON a.graph_id=r.graph_id AND a.subject_id=r.subject_id AND a.predicate='attestation-ref' WHERE r.graph_id='evaluations' AND r.predicate='result-ref'
UNION ALL SELECT r.object_value,'binding',b.object_value FROM edge r JOIN edge b ON b.graph_id=r.graph_id AND b.subject_id=r.subject_id AND b.predicate='binding-ref' WHERE r.graph_id='evaluations' AND r.predicate='result-ref'
UNION ALL SELECT r.object_value,'knowledge-cut',c.object_value FROM edge r JOIN edge c ON c.graph_id=r.graph_id AND c.subject_id=r.subject_id AND c.predicate='cut-ref' WHERE r.graph_id='evaluations' AND r.predicate='result-ref'
UNION ALL SELECT r.object_value,'revocation',v.object_value FROM edge r JOIN edge v ON v.graph_id=r.graph_id AND v.subject_id=r.subject_id AND v.predicate='revocation-ref' WHERE r.graph_id='evaluations' AND r.predicate='result-ref'
ORDER BY 1,2,3;
