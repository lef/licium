SELECT DISTINCT observation,root
FROM e23_receipt
WHERE root <> 'r0'
ORDER BY observation,root;
