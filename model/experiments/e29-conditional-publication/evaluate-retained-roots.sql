WITH traces(trace) AS (VALUES('a-first'),('b-first')) SELECT t.trace,f.root,COUNT(*) FROM traces t CROSS JOIN e29_fact f GROUP BY t.trace,f.root ORDER BY t.trace,f.root;
