SELECT DISTINCT case_label, occ_tag
FROM e12_state
WHERE tag_status = 'active'
ORDER BY case_label, occ_tag;
