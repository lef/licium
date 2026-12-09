SELECT
    model,
    logical_input_count,
    unique_applied_assertion_count,
    duplicate_count,
    current_fact_count,
    active_source_count
FROM pt2_f5_idempotency
ORDER BY model;
