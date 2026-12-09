SELECT r.case_id,r.purpose,r.audience,r.acting_role,r.evaluation_time,
CASE WHEN r.purpose=d.required_purpose AND r.audience=d.required_audience AND r.acting_role=d.required_role THEN 'included' ELSE 'rejected' END
FROM request r JOIN delegation d ON d.id=r.delegation_id
WHERE r.purpose IS NOT NULL AND r.audience IS NOT NULL AND r.acting_role IS NOT NULL
ORDER BY r.case_id;
