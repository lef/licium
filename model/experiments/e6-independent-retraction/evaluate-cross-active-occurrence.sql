SELECT asserted.op_id, asserted.source_id, asserted.id, asserted.value
FROM operations AS asserted
WHERE asserted.action = 'assert'
  AND asserted.seq <= 3
  AND NOT EXISTS (
      SELECT 1 FROM operations AS retract
      WHERE retract.action = 'retract'
        AND retract.seq <= 3
        AND retract.target_op = asserted.op_id
  )
ORDER BY asserted.op_id;
