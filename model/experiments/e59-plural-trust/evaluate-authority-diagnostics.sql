SELECT c.subject_id,'rejected','bridge-not-evaluated' FROM edge c JOIN edge v ON v.graph_id='bridges' AND v.subject_id=c.object_value AND v.predicate='verification' WHERE c.graph_id='diagnostic-cases' AND c.subject_id='raw-bridge' AND c.predicate='bridge-ref' AND v.object_value<>'verified'
UNION ALL
SELECT c.subject_id,'rejected','issuer-authority-mismatch' FROM edge c JOIN edge i ON i.graph_id='bridges' AND i.subject_id=c.object_value AND i.predicate='issuer-binding-ref' LEFT JOIN edge t ON t.graph_id='definitions' AND t.subject_id='trust-enterprise' AND t.predicate='accepted-issuer-binding' AND t.object_value=i.object_value WHERE c.graph_id='diagnostic-cases' AND c.subject_id='unrelated-authority' AND c.predicate='bridge-ref' AND t.object_value IS NULL
UNION ALL
SELECT c.subject_id,'rejected','writer-is-not-identity-authority' FROM edge c LEFT JOIN edge t ON t.graph_id='definitions' AND t.object_value=c.object_value WHERE c.graph_id='diagnostic-cases' AND c.subject_id='writer-only' AND c.predicate='writer-ref' AND t.object_value IS NULL
ORDER BY 1;
