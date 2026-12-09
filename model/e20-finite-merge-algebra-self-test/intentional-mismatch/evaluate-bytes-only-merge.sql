-- Intentionally wrong: a retraction of one occurrence removes its whole byte-equal pair.
SELECT MIN(a.occurrence_id), a.id, a.value
FROM e20_record AS a
WHERE a.kind = 'add'
  AND NOT EXISTS (
      SELECT 1
      FROM e20_record AS r
      WHERE r.kind = 'retract'
        AND r.id = a.id
        AND r.value = a.value
  )
GROUP BY a.id, a.value
ORDER BY MIN(a.occurrence_id);
