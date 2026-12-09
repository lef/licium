WITH selector_request(ordinal, selector, mode, argument) AS (
    VALUES
        (1, 'current-available', 'current', NULL),
        (2, 'exact', 'exact', 'r0'),
        (3, 'receipt', 'receipt', 'write-1')
),
resolved(ordinal, selector, root_handle) AS (
    SELECT
        ordinal,
        selector,
        CASE mode
            WHEN 'current' THEN (SELECT root_handle FROM current_available)
            WHEN 'exact' THEN argument
            WHEN 'receipt' THEN (
                SELECT root_handle
                FROM commit_receipt
                WHERE receipt = argument
            )
        END
    FROM selector_request
)
SELECT resolved.selector, state_value.root_handle, state_value.id, state_value.value
FROM resolved
JOIN state_value USING (root_handle)
ORDER BY resolved.ordinal, state_value.id, state_value.value;
