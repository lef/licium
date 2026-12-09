SELECT fixture_id, entity_id, attribute_or_relation_id, value_tag, type_id, payload_hex
FROM tuple_encoding
ORDER BY fixture_id, entity_id, attribute_or_relation_id, payload_hex;
