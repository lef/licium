WITH profile_versions AS (
    SELECT profile_id, version, MIN(content_id) AS content_id
    FROM profiles
    GROUP BY profile_id, version
)
SELECT request_id,
       CASE
           WHEN profile_versions.profile_id IS NULL AND EXISTS (
               SELECT 1 FROM profiles WHERE profiles.profile_id = profile_requests.profile_id
           ) THEN 'unknown-version'
           WHEN profile_versions.profile_id IS NULL THEN 'missing-profile'
           WHEN expected_content IS NOT NULL
            AND expected_content <> profile_versions.content_id THEN 'content-conflict'
           ELSE 'resolved'
       END AS diagnostic
FROM profile_requests
LEFT JOIN profile_versions
  ON profile_versions.profile_id = profile_requests.profile_id
 AND profile_versions.version = profile_requests.version
ORDER BY request_id;
