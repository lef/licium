WITH selected_secret AS (
    SELECT c.case_id, p.value
    FROM evaluation_case c
    JOIN object_field f
      ON f.object_id = c.definition_object_id
     AND f.field_name = 'include-value-kind'
    JOIN pair p
      ON p.subject_id = c.subject_id
     AND p.value_kind = f.value_ref
    WHERE p.value IN ('must-not-leak-recovery-secret', 'must-not-leak-agent-secret')
),
cases AS (
    SELECT case_id FROM evaluation_case
)
SELECT
    c.case_id,
    COUNT(s.value)
FROM cases c
LEFT JOIN selected_secret s ON s.case_id = c.case_id
GROUP BY c.case_id
ORDER BY c.case_id;
