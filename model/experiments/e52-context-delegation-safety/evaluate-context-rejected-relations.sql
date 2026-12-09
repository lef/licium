SELECT r.case_id,d.id,
CASE WHEN r.audience<>d.required_audience THEN 'scope-mismatch' ELSE 'acting-role-mismatch' END,
CASE WHEN r.audience<>d.required_audience THEN d.required_audience ELSE d.required_role END
FROM request r JOIN delegation d ON d.id=r.delegation_id
WHERE r.purpose IS NOT NULL AND r.audience IS NOT NULL AND r.acting_role IS NOT NULL
AND NOT (r.purpose=d.required_purpose AND r.audience=d.required_audience AND r.acting_role=d.required_role)
ORDER BY r.case_id;
