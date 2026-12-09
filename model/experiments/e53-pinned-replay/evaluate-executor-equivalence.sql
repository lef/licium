WITH lv AS (SELECT subject_id,value_kind,value FROM replay_value WHERE executor_case='local-r7'), pv AS (SELECT subject_id,value_kind,value FROM replay_value WHERE executor_case='peer-r7'),
lr AS (SELECT subject_id,predicate,object_id,authority_ref FROM replay_relation WHERE executor_case='local-r7'), pr AS (SELECT subject_id,predicate,object_id,authority_ref FROM replay_relation WHERE executor_case='peer-r7'),
vd AS (SELECT * FROM lv EXCEPT SELECT * FROM pv UNION ALL SELECT * FROM pv EXCEPT SELECT * FROM lv),
rd AS (SELECT * FROM lr EXCEPT SELECT * FROM pr UNION ALL SELECT * FROM pr EXCEPT SELECT * FROM lr)
SELECT 'replayed-relations',COUNT(*) FROM rd UNION ALL SELECT 'replayed-values',COUNT(*) FROM vd ORDER BY 1;
