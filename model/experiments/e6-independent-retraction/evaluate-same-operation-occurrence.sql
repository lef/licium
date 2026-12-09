SELECT asserted.op_id
FROM same_source_operations AS asserted
WHERE asserted.action = 'assert'
  AND NOT EXISTS (
      SELECT 1 FROM same_source_operations AS retract
      WHERE retract.action = 'retract' AND retract.target_op = asserted.op_id
  )
ORDER BY asserted.op_id;
