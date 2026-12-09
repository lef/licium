WITH required AS (
    SELECT c.case_id, COUNT(*) AS n
    FROM evaluation_case c
    JOIN object_field f ON f.object_id = c.definition_object_id AND f.field_name LIKE 'require-%'
    GROUP BY c.case_id
), matched AS (
    SELECT c.case_id, COUNT(*) AS n
    FROM evaluation_case c
    JOIN object_field f ON f.object_id = c.definition_object_id AND f.field_name LIKE 'require-%'
    JOIN context_binding b
      ON b.case_id = c.case_id
     AND b.binding_kind = substr(f.field_name, 9)
     AND b.binding_value = f.value_ref
    GROUP BY c.case_id
), valid AS (
    SELECT r.case_id FROM required r JOIN matched m ON m.case_id = r.case_id AND m.n = r.n
)
SELECT b.case_id, b.binding_kind, b.binding_value
FROM context_binding b JOIN valid v ON v.case_id = b.case_id
ORDER BY b.case_id, b.binding_kind, b.binding_value;
