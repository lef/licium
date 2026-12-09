WITH x(candidate,a,b,c) AS (VALUES('materialized-only',1,1,1),('ordinary-relations-evaluated',0,0,0)) SELECT * FROM x ORDER BY candidate;
