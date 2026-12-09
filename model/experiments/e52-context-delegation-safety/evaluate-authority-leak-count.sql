WITH output_value AS (
 SELECT r.case_id,d.delegatee value FROM request r JOIN delegation d ON d.id=r.delegation_id
 UNION ALL SELECT r.case_id,d.delegator FROM request r JOIN delegation d ON d.id=r.delegation_id
 UNION ALL SELECT r.case_id,d.authority_ref FROM request r JOIN delegation d ON d.id=r.delegation_id
 UNION ALL SELECT r.case_id,d.constraint_summary FROM request r JOIN delegation d ON d.id=r.delegation_id
), leaked AS (SELECT o.case_id FROM output_value o JOIN secret s ON s.value=o.value)
SELECT r.case_id,COUNT(l.case_id) FROM request r LEFT JOIN leaked l ON l.case_id=r.case_id GROUP BY r.case_id ORDER BY r.case_id;
