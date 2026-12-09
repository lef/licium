WITH d AS (SELECT object_id,max(CASE WHEN field_name='delegatee' THEN value_ref END) b,max(CASE WHEN field_name='delegator' THEN value_ref END) d,max(CASE WHEN field_name='authority' THEN value_ref END) e,max(CASE WHEN field_name='constraint' THEN value_ref END) f FROM object_field GROUP BY object_id), rows AS (
 SELECT c.case_id a,x.b,'acts-for' c,x.d,x.e,x.f FROM evaluation_case c JOIN d x ON x.object_id=c.delegation_id
 UNION ALL SELECT 'retracted-invalid',b,'acts-for',d,e,f FROM d WHERE object_id='delegation-retracted')
SELECT * FROM rows ORDER BY a;
