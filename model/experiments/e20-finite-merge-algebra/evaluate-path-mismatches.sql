WITH actual AS (
    SELECT DISTINCT i.path, r.kind, r.occurrence_id, r.id, r.value
    FROM e20_path_input AS i
    JOIN e20_record AS r ON r.replica = i.replica
),
reference AS (
    SELECT DISTINCT p.path, r.kind, r.occurrence_id, r.id, r.value
    FROM e20_path AS p
    JOIN e20_record AS r
      ON instr(p.reference_scope, r.replica) > 0
),
difference AS (
    SELECT a.path
    FROM actual AS a
    WHERE NOT EXISTS (
        SELECT 1 FROM reference AS r
        WHERE r.path = a.path
          AND r.kind = a.kind
          AND r.occurrence_id = a.occurrence_id
          AND r.id = a.id
          AND r.value = a.value
    )
    UNION ALL
    SELECT r.path
    FROM reference AS r
    WHERE NOT EXISTS (
        SELECT 1 FROM actual AS a
        WHERE a.path = r.path
          AND a.kind = r.kind
          AND a.occurrence_id = r.occurrence_id
          AND a.id = r.id
          AND a.value = r.value
    )
),
mismatch_count AS (
    SELECT path, COUNT(*) AS mismatches
    FROM difference
    GROUP BY path
)
SELECT p.path, COALESCE(m.mismatches, 0)
FROM e20_path AS p
LEFT JOIN mismatch_count AS m ON m.path = p.path
ORDER BY p.path;
