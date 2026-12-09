SELECT case_id,authority_id,root_id FROM accepted_head
UNION ALL SELECT 'grant-retract','authority-a','r-foreign-authority'
ORDER BY 1,2,3;
