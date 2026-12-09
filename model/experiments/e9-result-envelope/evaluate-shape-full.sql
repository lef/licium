WITH diagnostics AS (
    SELECT case_id, 'dangling-reference' AS diagnostic FROM case_traversal_signals WHERE dangling = 1
    UNION ALL SELECT case_id, 'depth-cutoff' FROM case_traversal_signals WHERE cutoff = 1
    UNION ALL SELECT case_id, 'profile-unresolved' FROM case_profile_signals WHERE resolved = 0
    UNION ALL SELECT case_id, 'profile-conflict' FROM case_profile_signals WHERE conflict = 1
), statuses AS (
    SELECT t.case_id, CASE
        WHEN p.resolved = 0 OR p.conflict = 1 THEN 'invalid'
        WHEN t.dangling = 1 OR t.cutoff = 1 THEN 'partial'
        ELSE 'complete' END AS status
    FROM case_traversal_signals t JOIN case_profile_signals p USING (case_id)
)
SELECT case_id, kind, field1, field2, field3, field4 FROM (
    SELECT case_id, 'selected' AS kind, id AS field1, value AS field2, '' AS field3, '' AS field4 FROM case_candidates WHERE selected = 1
    UNION ALL SELECT case_id, 'diagnostic', diagnostic, '', '', '' FROM diagnostics
    UNION ALL SELECT case_id, 'status', status, '', '', '' FROM statuses
    UNION ALL SELECT case_id, 'relation', from_id, to_id, '', '' FROM case_relations
    UNION ALL SELECT case_id, 'input', snapshot_ref, profile_id, version, parameter_ref FROM case_inputs
)
ORDER BY case_id, kind, field1, field2, field3, field4;
