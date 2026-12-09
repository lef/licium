SELECT path,occurrence_id,COUNT(*),COUNT(DISTINCT occurrence_id)
FROM e21_event WHERE kind='retract' GROUP BY path,occurrence_id ORDER BY path,occurrence_id;
