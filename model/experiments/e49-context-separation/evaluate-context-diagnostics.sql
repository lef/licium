SELECT c.case_id, 'context-unsatisfied', substr(f.field_name, 9)
FROM evaluation_case c
JOIN object_field f ON f.object_id=c.definition_object_id AND f.field_name LIKE 'require-%'
LEFT JOIN context_binding b
  ON b.case_id=c.case_id
 AND b.binding_kind=substr(f.field_name,9)
 AND b.binding_value=f.value_ref
WHERE b.case_id IS NULL
ORDER BY c.case_id, 2, 3;
