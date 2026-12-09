SELECT asserted.id, asserted.value, asserted.source_id, COUNT(*) AS active_count
FROM same_source_operations AS asserted
WHERE asserted.action = 'assert'
  AND NOT EXISTS (
      SELECT 1 FROM same_source_operations AS retract
      WHERE retract.action = 'retract' AND retract.target_op = asserted.op_id
  )
GROUP BY asserted.id, asserted.value, asserted.source_id
ORDER BY asserted.id, asserted.value, asserted.source_id;
