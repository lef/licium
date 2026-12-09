SELECT 'pair-encoding', fixture_id, subject_id, semantic_id, value_tag, type_id, payload_hex
FROM pair_projection
UNION ALL
SELECT 'tuple-encoding', fixture_id, subject_id, semantic_id, value_tag, type_id, payload_hex
FROM tuple_projection
UNION ALL
SELECT 'pair-relation', fixture_id, subject_id, semantic_id, 'R', 'entity-ref', hex(CAST(target_id AS BLOB))
FROM pair_relations
UNION ALL
SELECT 'tuple-relation', fixture_id, subject_id, semantic_id, 'R', 'entity-ref', hex(CAST(target_id AS BLOB))
FROM tuple_relations
ORDER BY 1, 2, 3, 4, 5, 6, 7;
