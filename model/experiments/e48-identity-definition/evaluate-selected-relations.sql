WITH RECURSIVE
walk(case_id, root_id, definition_object_id, subject_id, predicate, object_id, depth) AS (
    SELECT
        c.case_id,
        c.root_id,
        c.definition_object_id,
        r.subject_id,
        r.predicate,
        r.object_id,
        1
    FROM evaluation_case c
    JOIN relation r ON r.subject_id = c.subject_id
    JOIN root_member m
      ON m.root_id = c.root_id
     AND m.member_kind = 'relation'
     AND m.member_ref = r.relation_id
    UNION ALL
    SELECT
        w.case_id,
        w.root_id,
        w.definition_object_id,
        r.subject_id,
        r.predicate,
        r.object_id,
        w.depth + 1
    FROM walk w
    JOIN relation r ON r.subject_id = w.object_id
    JOIN root_member m
      ON m.root_id = w.root_id
     AND m.member_kind = 'relation'
     AND m.member_ref = r.relation_id
    WHERE w.depth < 3
),
allowed AS (
    SELECT object_id, value_ref AS predicate, 1 AS max_depth
    FROM object_field
    WHERE field_name = 'include-predicate'
    UNION ALL
    SELECT
        object_id,
        substr(value_ref, 1, instr(value_ref, ':') - 1),
        CAST(substr(value_ref, instr(value_ref, ':') + 1) AS INTEGER)
    FROM object_field
    WHERE field_name = 'include-predicate-depth'
)
SELECT
    w.case_id,
    w.subject_id,
    w.predicate,
    w.object_id,
    w.depth
FROM walk w
JOIN allowed a
  ON a.object_id = w.definition_object_id
 AND a.predicate = w.predicate
 AND w.depth <= a.max_depth
ORDER BY w.case_id, w.subject_id, w.predicate, w.object_id, w.depth;
