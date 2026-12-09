WITH resolved AS (
    SELECT
        r.case_id,
        r.requested_definition,
        CASE r.resolution_mode
            WHEN 'explicit' THEN r.requested_definition
            ELSE a.definition_object_id
        END AS resolved_definition
    FROM definition_request r
    LEFT JOIN active_definition a
      ON a.observation_id = r.observation_id
     AND a.definition_lineage_id = 'def-employment'
)
SELECT
    x.case_id,
    x.requested_definition,
    x.resolved_definition,
    d.result_id,
    CASE WHEN x.requested_definition = x.resolved_definition THEN 1 ELSE 0 END
FROM resolved x
JOIN definition_result d ON d.definition_object_id = x.resolved_definition
ORDER BY x.case_id;
