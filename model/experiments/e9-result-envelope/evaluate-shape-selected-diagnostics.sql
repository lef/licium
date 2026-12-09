WITH diagnostics AS (
    SELECT case_id, 'dangling-reference' AS diagnostic FROM case_traversal_signals WHERE dangling = 1
    UNION ALL SELECT case_id, 'depth-cutoff' FROM case_traversal_signals WHERE cutoff = 1
    UNION ALL SELECT case_id, 'profile-unresolved' FROM case_profile_signals WHERE resolved = 0
    UNION ALL SELECT case_id, 'profile-conflict' FROM case_profile_signals WHERE conflict = 1
)
SELECT case_id, kind, field1, field2 FROM (
    SELECT case_id, 'selected' AS kind, id AS field1, value AS field2 FROM case_candidates WHERE selected = 1
    UNION ALL
    SELECT case_id, 'diagnostic', diagnostic, '' FROM diagnostics
)
ORDER BY case_id, kind, field1, field2;
