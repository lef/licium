SELECT prov_kind,
       CASE
         WHEN locus = 'association' THEN 'retained'
         WHEN EXISTS (SELECT 1 FROM e11_ops) THEN 'retained'
         ELSE 'lost'
       END
FROM e11_prov
ORDER BY prov_kind;
