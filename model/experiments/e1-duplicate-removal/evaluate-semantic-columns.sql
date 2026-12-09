SELECT 'semantic-columns', group_concat(name, ',')
FROM (
    SELECT name
    FROM pragma_table_info('pairs')
    ORDER BY cid
);

