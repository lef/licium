WITH observation_difference AS (
    SELECT observed_head FROM (
        SELECT observed_head
        FROM publication_observed_head
        WHERE publication = 'e47-p-aware'
        EXCEPT
        SELECT observed_head
        FROM publication_observed_head
        WHERE publication = 'e47-p-unaware'
    )
    UNION ALL
    SELECT observed_head FROM (
        SELECT observed_head
        FROM publication_observed_head
        WHERE publication = 'e47-p-unaware'
        EXCEPT
        SELECT observed_head
        FROM publication_observed_head
        WHERE publication = 'e47-p-aware'
    )
), parent_difference AS (
    SELECT parent FROM (
        SELECT rp.parent
        FROM publication p JOIN root_parent rp ON rp.child = p.proposed_root
        WHERE p.publication = 'e47-p-aware'
        EXCEPT
        SELECT rp.parent
        FROM publication p JOIN root_parent rp ON rp.child = p.proposed_root
        WHERE p.publication = 'e47-p-unaware'
    )
    UNION ALL
    SELECT parent FROM (
        SELECT rp.parent
        FROM publication p JOIN root_parent rp ON rp.child = p.proposed_root
        WHERE p.publication = 'e47-p-unaware'
        EXCEPT
        SELECT rp.parent
        FROM publication p JOIN root_parent rp ON rp.child = p.proposed_root
        WHERE p.publication = 'e47-p-aware'
    )
)
SELECT 'e47-r3', 'observation-preserving',
       CASE WHEN EXISTS (SELECT 1 FROM observation_difference) THEN 2 ELSE 1 END
UNION ALL
SELECT 'e47-r3', 'parents-only',
       CASE WHEN EXISTS (SELECT 1 FROM parent_difference) THEN 2 ELSE 1 END
ORDER BY 1, 2;
