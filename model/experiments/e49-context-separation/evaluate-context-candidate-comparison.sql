WITH comparison(candidate,a,b,c,d) AS (
    VALUES
      ('c1-opaque-label',1,1,0,0),
      ('c2-explicit-bindings',1,1,1,1),
      ('c3-tenant',0,0,0,0),
      ('c4-authority-domain',0,0,0,0)
)
SELECT * FROM comparison ORDER BY candidate;
