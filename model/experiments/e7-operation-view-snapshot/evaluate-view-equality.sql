WITH balances AS (
    SELECT history_id, id, value,
           SUM(CASE action WHEN 'assert' THEN 1 ELSE -1 END) AS active_count
    FROM histories
    GROUP BY history_id, id, value
), views AS (
    SELECT history_id, id, value
    FROM balances
    WHERE active_count > 0
)
SELECT 'set-collapse' AS rule,
       CASE WHEN
           (SELECT COUNT(*) FROM views WHERE history_id = 'history-a') =
           (SELECT COUNT(*) FROM views WHERE history_id = 'history-b')
           AND NOT EXISTS (
               SELECT id, value FROM views WHERE history_id = 'history-a'
               EXCEPT SELECT id, value FROM views WHERE history_id = 'history-b'
           )
           AND NOT EXISTS (
               SELECT id, value FROM views WHERE history_id = 'history-b'
               EXCEPT SELECT id, value FROM views WHERE history_id = 'history-a'
           )
       THEN 'true' ELSE 'false' END AS view_equal;
