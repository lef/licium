SELECT DISTINCT asserted.id, asserted.value
FROM operations AS asserted
WHERE asserted.action = 'assert'
  AND asserted.seq <= 4
  AND NOT EXISTS (
      SELECT 1 FROM operations AS retract
      WHERE retract.action = 'retract'
        AND retract.seq <= 4
        AND retract.target_op = asserted.op_id
  )
ORDER BY asserted.id, asserted.value;
