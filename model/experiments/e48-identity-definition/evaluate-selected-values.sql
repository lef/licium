SELECT
    c.case_id,
    p.subject_id,
    p.value_kind,
    p.value
FROM evaluation_case c
JOIN object_field f
  ON f.object_id = c.definition_object_id
 AND f.field_name = 'include-value-kind'
JOIN pair p
  ON p.subject_id = c.subject_id
 AND p.value_kind = f.value_ref
JOIN root_member m
  ON m.root_id = c.root_id
 AND m.member_kind = 'pair'
 AND m.member_ref = p.subject_id || ':' || p.value_kind || ':' || p.value
ORDER BY c.case_id, p.subject_id, p.value_kind, p.value;
