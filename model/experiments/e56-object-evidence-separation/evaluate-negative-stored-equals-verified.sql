SELECT p.subject_id,'cut-verify','verified' FROM edge p WHERE p.graph_id='attestations' AND p.predicate='publication-ref' ORDER BY p.subject_id;
