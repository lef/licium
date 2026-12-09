WITH RECURSIVE reachable(id) AS (
    VALUES ('start')
    UNION
    SELECT pairs.value
    FROM reachable
    JOIN pairs ON pairs.id = reachable.id
    JOIN profiles ON profiles.profile_id = 'profile/example'
                 AND profiles.version = 'v1'
                 AND profiles.from_id = pairs.id
                 AND profiles.to_id = pairs.value
                 AND profiles.kind = 'Ref'
)
SELECT id FROM reachable ORDER BY id;
