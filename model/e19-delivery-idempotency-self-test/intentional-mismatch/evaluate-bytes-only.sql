-- Intentionally wrong: byte equality collapses independent occurrences.
SELECT case_id, MIN(occurrence_id), id, value
FROM e19_receipt
WHERE case_id = 'case-replay'
GROUP BY case_id, id, value
ORDER BY case_id, MIN(occurrence_id);
