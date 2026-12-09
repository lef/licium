SELECT case_id,
       CASE ctx WHEN 'ctx-ref' THEN 'Ref' ELSE 'Literal' END,
       'Profile-derived'
FROM e10_assoc
ORDER BY case_id;
