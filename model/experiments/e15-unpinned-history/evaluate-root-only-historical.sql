SELECT
    requested_root,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM e15_pinned_state
            WHERE root_label = requested_root
        ) THEN 'available'
        ELSE 'unavailable'
    END AS status,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM e15_pinned_state
            WHERE root_label = requested_root
        ) THEN 'pinned-state-retained'
        ELSE 'unpinned-state-and-history-not-retained'
    END AS reason
FROM e15_request
ORDER BY requested_root;
