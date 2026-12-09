SELECT
    c.case_id,
    'missing-required-value',
    f.value_ref
FROM evaluation_case c
JOIN object_field f
  ON f.object_id = c.definition_object_id
 AND f.field_name = 'require-value-kind'
WHERE NOT EXISTS (
    SELECT 1
    FROM pair p
    JOIN root_member m
      ON m.root_id = c.root_id
     AND m.member_kind = 'pair'
     AND m.member_ref = p.subject_id || ':' || p.value_kind || ':' || p.value
    WHERE p.subject_id = c.subject_id
      AND p.value_kind = f.value_ref
)
UNION ALL
SELECT
    c.case_id,
    'traversal-not-expressible',
    f.value_ref
FROM evaluation_case c
JOIN object_field f
  ON f.object_id = c.definition_object_id
 AND f.field_name = 'include-predicate'
WHERE c.definition_candidate = 'd2-values-relations'
  AND NOT EXISTS (
      SELECT 1 FROM relation r
      WHERE r.subject_id = c.subject_id
        AND r.predicate = f.value_ref
  )
ORDER BY 1, 2, 3;
