SELECT
    c.case_id,
    r.subject_id,
    r.predicate,
    r.object_id,
    1
FROM evaluation_case c
JOIN relation r ON r.subject_id = c.subject_id
WHERE 0
ORDER BY 1, 2, 3, 4, 5;
