SELECT s.scope,s.value,MIN(a.id) FROM e24_unique_scope s JOIN e24_association a ON a.value=s.value GROUP BY s.scope,s.value ORDER BY s.scope,s.value;
