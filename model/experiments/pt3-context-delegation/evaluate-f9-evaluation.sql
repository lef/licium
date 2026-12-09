SELECT
    model,
    case_id,
    grant_id,
    authority_input_status,
    diagnostic
FROM pt3_f9_evaluation
ORDER BY model, case_order;
