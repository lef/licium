WITH requested AS (
    SELECT requested_seq FROM e15_request
),
latest AS (
    SELECT
        id,
        value,
        MAX(seq) AS latest_seq
    FROM e15_transition, requested
    WHERE seq <= requested_seq
    GROUP BY id, value
),
active AS (
    SELECT transition.id, transition.value
    FROM latest
    JOIN e15_transition AS transition
      ON transition.id = latest.id
     AND transition.value = latest.value
     AND transition.seq = latest.latest_seq
    WHERE transition.op = 'add'
)
SELECT id, value
FROM active
ORDER BY id, value;
