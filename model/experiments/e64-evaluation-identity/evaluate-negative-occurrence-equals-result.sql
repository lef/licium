SELECT s.subject_id,s.object_value,'persisted-only','yes' FROM edge s WHERE s.graph_id='persistence-cases' AND s.predicate='same-logical-result' ORDER BY s.subject_id;
