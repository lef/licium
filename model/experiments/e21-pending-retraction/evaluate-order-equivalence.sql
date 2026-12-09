WITH active AS (SELECT DISTINCT a.path,a.occurrence_id FROM e21_event a WHERE a.kind='add' AND NOT EXISTS (SELECT 1 FROM e21_event r WHERE r.path=a.path AND r.kind='retract' AND r.occurrence_id=a.occurrence_id))
SELECT path,COUNT(*),MIN(occurrence_id) FROM active GROUP BY path ORDER BY path;
