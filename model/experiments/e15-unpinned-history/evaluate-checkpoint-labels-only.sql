SELECT
    requested_root,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM e15_checkpoint_label
            WHERE root_label = requested_root
        ) THEN 'available'
        ELSE 'unavailable'
    END AS status,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM e15_checkpoint_label
            WHERE root_label = requested_root
        ) THEN 'checkpoint-state-retained'
        ELSE 'transition-order-not-retained'
    END AS reason
FROM e15_request
ORDER BY requested_root;
