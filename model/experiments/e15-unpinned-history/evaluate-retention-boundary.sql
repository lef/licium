SELECT annotation_kind, value
FROM (
    SELECT 'h3' AS annotation_kind, 'qualitatively-forces-history' AS value
    UNION ALL
    SELECT 'retention-cost', 'not-minimal'
)
ORDER BY annotation_kind;
