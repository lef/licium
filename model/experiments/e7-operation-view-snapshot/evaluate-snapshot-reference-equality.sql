WITH comparisons(left_ref, right_ref) AS (
    VALUES ('c3', 'c3'), ('c3', 'c4')
)
SELECT left_ref, right_ref,
       CASE WHEN left_ref = right_ref THEN 'true' ELSE 'false' END AS reference_equal
FROM comparisons
ORDER BY left_ref, right_ref;
