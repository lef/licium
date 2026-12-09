SELECT case_id,'context-bindings',context_ref FROM evaluation_request
UNION ALL SELECT case_id,'definition',definition_ref FROM evaluation_request
UNION ALL SELECT case_id,'evaluation-profile',profile_ref FROM evaluation_request
UNION ALL SELECT case_id,'evaluation-time',evaluation_time FROM evaluation_request
UNION ALL SELECT case_id,'trust-revision',trust_ref FROM evaluation_request
ORDER BY 1,2,3;
