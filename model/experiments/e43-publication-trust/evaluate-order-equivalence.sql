WITH stored_publication AS (
    SELECT d.trace, p.publication, p.authority_domain, p.root
    FROM delivery d
    JOIN publication_object p ON p.publication = d.object_id
    WHERE d.kind = 'publication'
), stored_attestation AS (
    SELECT d.trace, a.publication, a.binding
    FROM delivery d
    JOIN attestation_object a ON a.attestation = d.object_id
    WHERE d.kind = 'attestation'
), accepted AS (
    SELECT p.trace, p.publication, p.root
    FROM stored_publication p
    JOIN stored_attestation a
      ON a.trace = p.trace AND a.publication = p.publication
    JOIN trust_rule tr
      ON tr.trust_revision = 'trust-v1'
     AND tr.authority_domain = p.authority_domain
     AND tr.binding = a.binding
), traces AS (
    SELECT DISTINCT trace FROM delivery
)
SELECT
    t.trace,
    (SELECT COUNT(*) FROM accepted a WHERE a.trace = t.trace),
    (SELECT MIN(root) FROM accepted a WHERE a.trace = t.trace),
    (SELECT COUNT(*) FROM accepted a
      WHERE a.trace = t.trace
        AND NOT EXISTS (
            SELECT 1 FROM accepted r
            WHERE r.trace = 'publication-first'
              AND r.publication = a.publication
              AND r.root = a.root
        ))
    +
    (SELECT COUNT(*) FROM accepted r
      WHERE r.trace = 'publication-first'
        AND NOT EXISTS (
            SELECT 1 FROM accepted a
            WHERE a.trace = t.trace
              AND a.publication = r.publication
              AND a.root = r.root
        ))
FROM traces t
ORDER BY t.trace;
