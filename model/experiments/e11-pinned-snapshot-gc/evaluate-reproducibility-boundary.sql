WITH results(kind, status, condition) AS (
    SELECT 'byte',
           CASE WHEN exact_object_pinned = 'yes' AND encoding_pinned = 'yes'
                THEN 'available' ELSE 'unavailable' END,
           CASE WHEN exact_object_pinned = 'yes' AND encoding_pinned = 'yes'
                THEN 'exact-object-and-encoding-pinned'
                ELSE 'exact-object-or-encoding-not-pinned' END
    FROM e11_byte_pin
    UNION ALL
    SELECT 'history',
           CASE WHEN EXISTS (SELECT 1 FROM e11_ops) THEN 'available' ELSE 'unavailable' END,
           CASE WHEN EXISTS (SELECT 1 FROM e11_ops) THEN 'operations-retained' ELSE 'operations-pruned' END
    UNION ALL
    SELECT 'semantic',
           CASE WHEN NOT EXISTS (
               SELECT 1 FROM e11_assoc_state AS s
               LEFT JOIN e11_object AS o ON o.object_label = s.object_label
               WHERE o.object_label IS NULL
           ) THEN 'available' ELSE 'unavailable' END,
           CASE WHEN NOT EXISTS (
               SELECT 1 FROM e11_assoc_state AS s
               LEFT JOIN e11_object AS o ON o.object_label = s.object_label
               WHERE o.object_label IS NULL
           ) THEN 'pinned-closure-reachable' ELSE 'pinned-closure-incomplete' END
)
SELECT kind, status, condition
FROM results
ORDER BY kind, status;
