SELECT request_id,
       CASE
           WHEN request_kind = 'pair-only' THEN 'target-required'
           WHEN NOT EXISTS (
               SELECT 1 FROM operations AS asserted
               WHERE asserted.action = 'assert' AND asserted.op_id = invalid_requests.target_op
           ) THEN 'target-not-found'
           WHEN EXISTS (
               SELECT 1 FROM operations AS retract
               WHERE retract.action = 'retract' AND retract.target_op = invalid_requests.target_op
           ) THEN 'already-retracted'
           ELSE 'valid'
       END AS diagnostic
FROM invalid_requests
ORDER BY request_id;
