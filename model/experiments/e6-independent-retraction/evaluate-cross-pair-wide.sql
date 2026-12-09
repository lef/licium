WITH retracted_pairs AS (
    SELECT asserted.id, asserted.value
    FROM operations AS retract
    JOIN operations AS asserted ON asserted.op_id = retract.target_op
    WHERE retract.action = 'retract' AND retract.seq <= 3
)
SELECT DISTINCT asserted.id, asserted.value
FROM operations AS asserted
WHERE asserted.action = 'assert'
  AND asserted.seq <= 3
  AND NOT EXISTS (
      SELECT 1 FROM retracted_pairs AS removed
      WHERE removed.id = asserted.id AND removed.value = asserted.value
  )
ORDER BY asserted.id, asserted.value;
