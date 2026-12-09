SELECT case_id,'context-unsatisfied',
CASE WHEN purpose IS NULL AND audience IS NULL AND acting_role IS NULL THEN 'all-required-bindings'
     WHEN audience IS NULL THEN 'audience' ELSE 'purpose' END
FROM request WHERE purpose IS NULL OR audience IS NULL OR acting_role IS NULL ORDER BY case_id;
