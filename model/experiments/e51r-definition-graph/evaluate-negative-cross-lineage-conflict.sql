WITH facts AS (
    SELECT f.subject_id AS fact_id,
           max(CASE WHEN f.predicate='effect' THEN f.object_value END) AS effect,
           max(CASE WHEN f.predicate='lineage' THEN f.object_value END) AS lineage
    FROM edge f
    WHERE f.graph_id='heads-grant-retract' AND f.subject_id LIKE 'fact-%'
    GROUP BY f.subject_id
), wrong_witness AS (
    SELECT count(*) AS witness_count FROM facts l JOIN facts r ON l.effect='grant' AND r.effect='retract'
)
SELECT 'eval-compatible','heads-grant-retract','def-compatible-heads','complete','concurrent-identity-result',0
UNION ALL
SELECT 'eval-conflict','heads-grant-retract','def-grant-retract-conflict','conflict','conflict-observation',witness_count
FROM wrong_witness
ORDER BY 1;
