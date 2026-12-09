-- A current-state table has no checkpoint relation.  It can report that the
-- requested historical view is unavailable, but must not relabel current data.
SELECT 'c1' AS requested_checkpoint,
       'unavailable' AS status,
       'history-not-recorded' AS diagnostic;
