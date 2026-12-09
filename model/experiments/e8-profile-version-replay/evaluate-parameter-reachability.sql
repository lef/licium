WITH RECURSIVE reachable(parameter_id, id) AS (
    SELECT parameter_id, start_id FROM parameters
    UNION
    SELECT reachable.parameter_id, pairs.value
    FROM reachable
    JOIN pairs ON pairs.id = reachable.id
    JOIN profiles ON profiles.profile_id = 'profile/example'
                 AND profiles.version = 'v1'
                 AND profiles.from_id = pairs.id
                 AND profiles.to_id = pairs.value
                 AND profiles.kind = 'Ref'
)
SELECT parameter_id, COUNT(DISTINCT id) AS reachable_count
FROM reachable
GROUP BY parameter_id
ORDER BY parameter_id;
