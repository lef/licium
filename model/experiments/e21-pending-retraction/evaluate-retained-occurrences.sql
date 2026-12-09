SELECT DISTINCT a.path,a.occurrence_id,a.id,a.value,
CASE WHEN EXISTS (SELECT 1 FROM e21_event r WHERE r.path=a.path AND r.kind='retract' AND r.occurrence_id=a.occurrence_id) THEN 'inactive' ELSE 'active' END
FROM e21_event a WHERE a.kind='add' ORDER BY a.path,a.occurrence_id;
