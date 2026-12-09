SELECT
    model,
    association_or_assertion_count,
    mandatory_value_semantic_id_count,
    projection_value_decode_count,
    predicate_requires_value_decode_or_index,
    hidden_tuple_candidate
FROM field_matrix
ORDER BY model;
