CREATE TABLE edge(graph_id TEXT NOT NULL,subject_id TEXT NOT NULL,predicate TEXT NOT NULL,object_value TEXT NOT NULL,PRIMARY KEY(graph_id,subject_id,predicate,object_value));
INSERT INTO edge VALUES
('objects','publication-personal','attestation-ref','attestation-personal'),('objects','publication-personal','binding-ref','binding-personal'),('objects','publication-personal','writer-ref','repository-writer'),
('cuts','cut-offline','contains','attestation-personal'),('cuts','cut-offline','contains','binding-personal'),('cuts','cut-offline','contains','publication-personal'),
('cuts','cut-bridged','contains','attestation-personal'),('cuts','cut-bridged','contains','binding-personal'),('cuts','cut-bridged','contains','bridge-valid'),('cuts','cut-bridged','contains','publication-personal'),
('cuts','cut-unrelated','contains','attestation-personal'),('cuts','cut-unrelated','contains','binding-personal'),('cuts','cut-unrelated','contains','bridge-unrelated'),('cuts','cut-unrelated','contains','publication-personal'),
('definitions','trust-enterprise','accepted-issuer-binding','binding-enterprise'),('definitions','trust-enterprise','perspective','enterprise'),
('definitions','trust-personal','accepted-self-binding','binding-personal'),('definitions','trust-personal','perspective','personal'),
('bridges','bridge-raw','issuer-binding-ref','binding-enterprise'),('bridges','bridge-raw','subject-binding-ref','binding-personal'),('bridges','bridge-raw','verification','unobserved'),
('bridges','bridge-unrelated','issuer-binding-ref','binding-unrelated'),('bridges','bridge-unrelated','subject-binding-ref','binding-personal'),('bridges','bridge-unrelated','verification','verified'),
('bridges','bridge-valid','issuer-binding-ref','binding-enterprise'),('bridges','bridge-valid','subject-binding-ref','binding-personal'),('bridges','bridge-valid','verification','verified'),
('requests','enterprise-after','cut-ref','cut-bridged'),('requests','enterprise-after','definition-ref','trust-enterprise'),('requests','enterprise-after','time-ref','time-20'),
('requests','enterprise-before','cut-ref','cut-offline'),('requests','enterprise-before','definition-ref','trust-enterprise'),('requests','enterprise-before','time-ref','time-20'),
('requests','personal-offline','cut-ref','cut-offline'),('requests','personal-offline','definition-ref','trust-personal'),('requests','personal-offline','time-ref','time-20'),
('requests','unrelated-after','cut-ref','cut-unrelated'),('requests','unrelated-after','definition-ref','trust-enterprise'),('requests','unrelated-after','time-ref','time-20'),
('site-requests','enterprise-site','request-ref','enterprise-after'),('site-requests','personal-site','request-ref','enterprise-before'),('site-requests','personal-site','request-ref','personal-offline'),
('diagnostic-cases','raw-bridge','bridge-ref','bridge-raw'),('diagnostic-cases','unrelated-authority','bridge-ref','bridge-unrelated'),('diagnostic-cases','writer-only','writer-ref','repository-writer');
