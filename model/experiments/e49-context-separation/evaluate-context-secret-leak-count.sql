WITH secret(value) AS (
    SELECT value FROM pair WHERE value_kind IN ('company-private-key','family-private-note','recovery-secret')
), selected AS (
    SELECT c.case_id, p.value
    FROM evaluation_case c
    JOIN object_field f ON f.object_id=c.definition_object_id AND f.field_name='include-value-kind'
    JOIN pair p ON p.subject_id=c.subject_id AND p.value_kind=f.value_ref
), leaked AS (
    SELECT s.case_id, s.value FROM selected s JOIN secret x ON x.value=s.value
)
SELECT c.case_id, COUNT(l.value)
FROM evaluation_case c LEFT JOIN leaked l ON l.case_id=c.case_id
GROUP BY c.case_id ORDER BY c.case_id;
