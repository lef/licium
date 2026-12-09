SELECT case_label, COUNT(DISTINCT occ_tag)
FROM e12_state
WHERE tag_status = 'active'
GROUP BY case_label
ORDER BY case_label;
