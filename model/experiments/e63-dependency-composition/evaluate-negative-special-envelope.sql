SELECT 'meta:'||r.object_value,'meta-validation','finding','special-envelope' FROM edge r WHERE r.graph_id='validation-requests' AND r.predicate='result-ref' ORDER BY 1;
