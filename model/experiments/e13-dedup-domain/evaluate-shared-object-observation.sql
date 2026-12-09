SELECT domain_kind,
       CASE WHEN COUNT(DISTINCT object_label) = 1 THEN 'shared' ELSE 'not-shared' END
FROM e13_store
GROUP BY domain_kind
ORDER BY domain_kind;
