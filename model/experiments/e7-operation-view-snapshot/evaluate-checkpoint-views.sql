WITH checkpoints(checkpoint, cutoff) AS (
    VALUES ('c0', 0), ('c1', 1), ('c2', 2), ('c3', 3), ('c4', 4), ('c5', 5)
)
SELECT checkpoint, asserted.id, asserted.value
FROM checkpoints
JOIN snapshot_operations AS asserted
  ON asserted.action = 'assert' AND asserted.seq <= checkpoints.cutoff
WHERE NOT EXISTS (
    SELECT 1 FROM snapshot_operations AS retract
    WHERE retract.action = 'retract'
      AND retract.seq <= checkpoints.cutoff
      AND retract.target_op = asserted.op_id
)
GROUP BY checkpoint, asserted.id, asserted.value
ORDER BY checkpoint, asserted.id, asserted.value;
