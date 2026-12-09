SELECT 'tombstone-gc', 'not-tested'
UNION ALL SELECT 'tombstone-retained', 'required-by-this-fixture'
ORDER BY 1;
