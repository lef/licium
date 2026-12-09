SELECT s.scope,s.value,COUNT(*),'uniqueness-conflict' FROM e24_unique_scope s JOIN e24_association a ON a.value=s.value GROUP BY s.scope,s.value HAVING COUNT(*)>1 ORDER BY s.scope,s.value;
