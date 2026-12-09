SELECT
    p.fixture_id,
    p.subject_id,
    p.semantic_id,
    CAST(unhex(p.payload_hex) AS TEXT) AS target_id
FROM pair_projection AS p
JOIN entity_registry AS e
  ON hex(CAST(e.entity_id AS BLOB)) = p.payload_hex
ORDER BY p.fixture_id, p.subject_id, p.semantic_id, target_id;
