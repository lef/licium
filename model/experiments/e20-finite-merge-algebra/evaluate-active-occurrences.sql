SELECT DISTINCT a.occurrence_id, a.id, a.value
FROM e20_record AS a
WHERE a.kind = 'add'
  AND NOT EXISTS (
      SELECT 1
      FROM e20_record AS r
      WHERE r.kind = 'retract'
        AND r.occurrence_id = a.occurrence_id
  )
ORDER BY a.occurrence_id;
