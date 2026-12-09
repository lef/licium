WITH heads AS (
    SELECT * FROM l.snapshot_head
    UNION ALL
    SELECT * FROM p.snapshot_head
), counts AS (
    SELECT executor, phase, authority_domain, COUNT(*) AS head_count
    FROM heads
    GROUP BY executor, phase, authority_domain
)
SELECT
    h.executor,
    h.phase,
    h.authority_domain,
    CASE WHEN c.head_count > 1 THEN 'concurrent-heads' ELSE 'single-head' END,
    c.head_count,
    h.root
FROM heads h
JOIN counts c
  ON c.executor = h.executor
 AND c.phase = h.phase
 AND c.authority_domain = h.authority_domain
ORDER BY h.executor, h.phase, h.root;
