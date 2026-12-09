SELECT subject_id,object_value,'yes' FROM edge WHERE graph_id='recorded-results' AND predicate='has-result' AND object_value='result-current' ORDER BY subject_id,object_value;
