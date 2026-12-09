WITH measures AS (
    SELECT 'distinct-occurrences' AS measure,
           COUNT(DISTINCT occurrence_id) AS count
    FROM e20_record
    WHERE kind = 'add'
    UNION ALL
    SELECT 'retraction-targets', COUNT(DISTINCT occurrence_id)
    FROM e20_record
    WHERE kind = 'retract'
    UNION ALL
    SELECT 'semantic-pairs', COUNT(*)
    FROM (
        SELECT DISTINCT id, value
        FROM e20_record
        WHERE kind = 'add'
    )
)
SELECT measure, count
FROM measures
ORDER BY measure;
