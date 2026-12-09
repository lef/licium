SELECT 'after-accepted', root, 'complete'
FROM root
WHERE available_from <= 4
ORDER BY root;

