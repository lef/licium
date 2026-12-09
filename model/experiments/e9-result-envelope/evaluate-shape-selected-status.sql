WITH statuses AS (
    SELECT t.case_id, CASE
        WHEN p.resolved = 0 OR p.conflict = 1 THEN 'invalid'
        WHEN t.dangling = 1 OR t.cutoff = 1 THEN 'partial'
        ELSE 'complete' END AS status
    FROM case_traversal_signals t JOIN case_profile_signals p USING (case_id)
)
SELECT case_id, kind, field1, field2 FROM (
    SELECT case_id, 'selected' AS kind, id AS field1, value AS field2 FROM case_candidates WHERE selected = 1
    UNION ALL SELECT case_id, 'status', status, '' FROM statuses
)
ORDER BY case_id, kind, field1, field2;
