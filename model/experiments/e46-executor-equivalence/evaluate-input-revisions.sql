SELECT executor, phase, trust_revision, profile_revision FROM l.evaluation_input
UNION ALL
SELECT executor, phase, trust_revision, profile_revision FROM p.evaluation_input
ORDER BY executor, phase;

