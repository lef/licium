SELECT fixture_id, subject_id, canonical_value
FROM pair_encoding
ORDER BY fixture_id, subject_id, semantic_id, payload_hex;
