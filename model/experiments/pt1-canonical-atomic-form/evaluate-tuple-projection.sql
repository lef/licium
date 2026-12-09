SELECT fixture_id, subject_id, semantic_id, value_tag, type_id, payload_hex
FROM tuple_projection
ORDER BY fixture_id, subject_id, semantic_id, payload_hex;
