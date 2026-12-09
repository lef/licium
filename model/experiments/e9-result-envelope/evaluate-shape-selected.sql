SELECT case_id, 'selected' AS kind, id AS field1, value AS field2
FROM case_candidates WHERE selected = 1
ORDER BY case_id, kind, field1, field2;
