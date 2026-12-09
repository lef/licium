INSERT INTO grant_evaluation (
    redelegation_requested,
    requested_scope,
    evaluation_point,
    case_order,
    case_id
)
SELECT
    redelegation_requested,
    requested_scope,
    evaluation_point,
    case_order,
    case_id
FROM grant_evaluation_import
ORDER BY case_order DESC;
