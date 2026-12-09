SELECT r.case_id,d.delegatee,'acts-for',d.delegator,d.authority_ref,d.constraint_summary
FROM request r JOIN delegation d ON d.id=r.delegation_id
WHERE r.purpose=d.required_purpose AND r.audience=d.required_audience AND r.acting_role=d.required_role
ORDER BY r.case_id;
