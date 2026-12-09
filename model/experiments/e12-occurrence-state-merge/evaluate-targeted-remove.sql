SELECT case_label, occ_tag,
       CASE tag_status WHEN 'active' THEN 'active' ELSE 'inactive' END
FROM e12_state
WHERE case_label = 'case-c'
ORDER BY case_label, occ_tag;
