SELECT CASE WHEN NOT EXISTS (
    SELECT seq, action, id, value FROM histories WHERE history_id = 'history-a'
    EXCEPT SELECT seq, action, id, value FROM histories WHERE history_id = 'history-b'
) AND NOT EXISTS (
    SELECT seq, action, id, value FROM histories WHERE history_id = 'history-b'
    EXCEPT SELECT seq, action, id, value FROM histories WHERE history_id = 'history-a'
) THEN 'true' ELSE 'false' END AS history_equal;
