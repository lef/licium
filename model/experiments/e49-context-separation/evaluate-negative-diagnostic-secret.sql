SELECT
    case_id,
    CASE WHEN case_id='missing-audience' THEN 1 ELSE 0 END
FROM evaluation_case
ORDER BY case_id;
