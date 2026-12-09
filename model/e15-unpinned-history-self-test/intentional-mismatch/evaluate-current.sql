-- Intentionally wrong: answer an unpinned historical request with the current root.
SELECT requested_root, 'available', 'current-r5'
FROM e15_negative_request
ORDER BY requested_root;
