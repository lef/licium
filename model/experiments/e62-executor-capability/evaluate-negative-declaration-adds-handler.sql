SELECT handler_ref,primitive_ref,semantics_ref,'yes' FROM implemented_handler UNION ALL SELECT 'handler-trusted-clock','trusted-clock','semantics-clock-v1','yes' ORDER BY 1;
