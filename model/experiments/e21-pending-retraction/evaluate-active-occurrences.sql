SELECT DISTINCT a.path,a.occurrence_id,a.id,a.value FROM e21_event a
WHERE a.kind='add' AND NOT EXISTS (SELECT 1 FROM e21_event r WHERE r.path=a.path AND r.kind='retract' AND r.occurrence_id=a.occurrence_id)
ORDER BY a.path,a.occurrence_id;
