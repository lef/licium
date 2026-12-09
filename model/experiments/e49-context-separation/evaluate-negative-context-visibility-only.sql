SELECT c.case_id, r.subject_id, r.predicate, r.object_id
FROM evaluation_case c CROSS JOIN relation r
WHERE c.case_id IN ('consumer','employment','father','ops')
ORDER BY c.case_id, r.subject_id, r.predicate, r.object_id;
