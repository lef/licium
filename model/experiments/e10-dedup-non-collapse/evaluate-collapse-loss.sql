WITH distinctions AS (
    SELECT 'id' AS distinction_kind, value_bytes AS content_label,
           COUNT(DISTINCT id_label) AS input_count
    FROM e10_assoc GROUP BY value_bytes
    UNION ALL
    SELECT 'intent', value_bytes,
           COUNT(DISTINCT CASE ctx WHEN 'ctx-ref' THEN 'Ref' ELSE 'Literal' END)
    FROM e10_assoc GROUP BY value_bytes
    UNION ALL
    SELECT 'occurrence', value_bytes, COUNT(DISTINCT occ_label)
    FROM e10_assoc GROUP BY value_bytes
    UNION ALL
    SELECT 'source', value_bytes, COUNT(DISTINCT src_label)
    FROM e10_assoc GROUP BY value_bytes
)
SELECT distinction_kind, content_label, input_count, 1
FROM distinctions
ORDER BY distinction_kind;
