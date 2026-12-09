INSERT INTO grant_evaluation (
    case_id,
    case_order,
    evaluation_point,
    requested_scope,
    redelegation_requested
)
SELECT
    case_id,
    case_order,
    evaluation_point,
    requested_scope,
    redelegation_requested
FROM grant_evaluation_import
ORDER BY case_order;
