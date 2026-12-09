SELECT annotation_kind, value
FROM (
    SELECT 'checkpoint-labels-only' AS annotation_kind,
           'pinned-root-labels-and-states-no-transitions' AS value
    UNION ALL
    SELECT 'ordered-history', 'ordered-transitions-t1-t5'
    UNION ALL
    SELECT 'root-only', 'current-and-pinned-roots-only'
)
ORDER BY annotation_kind;
