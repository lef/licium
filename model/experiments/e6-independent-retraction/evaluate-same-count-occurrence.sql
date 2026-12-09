-- No assertion identity exists in same_source_count_events.  The faithful
-- occurrence relation is empty; emitting an assert ID would fabricate data.
SELECT CAST(NULL AS TEXT) AS assertion_id
WHERE 0;
