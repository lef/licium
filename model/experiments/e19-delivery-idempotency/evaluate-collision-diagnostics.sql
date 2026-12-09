SELECT case_id,
       delivery_id,
       'collision' AS diagnostic,
       COUNT(DISTINCT payload_label) AS distinct_payload_count
FROM e19_receipt
WHERE case_id = 'case-collision'
GROUP BY case_id, delivery_id
HAVING COUNT(DISTINCT payload_label) > 1
ORDER BY case_id, delivery_id;
