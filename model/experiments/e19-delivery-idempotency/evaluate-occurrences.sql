SELECT DISTINCT case_id, occurrence_id, id, value
FROM e19_receipt
WHERE case_id = 'case-replay'
ORDER BY case_id, occurrence_id;
