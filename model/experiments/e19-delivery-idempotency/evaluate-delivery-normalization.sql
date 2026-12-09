SELECT case_id,
       delivery_id,
       COUNT(*) AS receipt_count,
       COUNT(DISTINCT payload_label) AS distinct_payload_count,
       CASE
           WHEN COUNT(*) > 1 AND COUNT(DISTINCT payload_label) = 1
               THEN 'replay-normalized'
           ELSE 'distinct-delivery'
       END AS normalization
FROM e19_receipt
WHERE case_id = 'case-replay'
GROUP BY case_id, delivery_id
ORDER BY case_id, delivery_id;
