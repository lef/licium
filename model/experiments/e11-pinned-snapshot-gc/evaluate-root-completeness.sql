WITH required AS (
    SELECT r.root_label, o.object_kind, o.object_label
    FROM e11_reach_assoc AS r
    JOIN e11_object_of AS o ON o.assoc_label = r.assoc_label
    WHERE o.object_kind = 'content' OR r.is_ref = 1
), missing AS (
    SELECT q.root_label, q.object_kind
    FROM required AS q
    LEFT JOIN e11_declared_object AS d
      ON d.root_label = q.root_label AND d.object_label = q.object_label
    WHERE d.object_label IS NULL
)
SELECT roots.root_label,
       CASE WHEN COUNT(m.object_kind) = 0 THEN 'true' ELSE 'false' END,
       COALESCE(MIN(m.object_kind), 'none')
FROM (SELECT DISTINCT root_label FROM e11_reach_assoc) AS roots
LEFT JOIN missing AS m ON m.root_label = roots.root_label
GROUP BY roots.root_label
ORDER BY roots.root_label;
