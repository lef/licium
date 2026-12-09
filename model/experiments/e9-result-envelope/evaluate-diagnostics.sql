SELECT diagnostic
FROM (
    SELECT 'dangling-reference' AS diagnostic FROM traversal_signals WHERE dangling = 1
    UNION ALL SELECT 'depth-cutoff' FROM traversal_signals WHERE cutoff = 1
    UNION ALL SELECT 'profile-unresolved' FROM profile_signals WHERE resolved = 0
    UNION ALL SELECT 'profile-conflict' FROM profile_signals WHERE conflict = 1
)
ORDER BY diagnostic;
