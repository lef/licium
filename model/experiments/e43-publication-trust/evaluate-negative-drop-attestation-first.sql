WITH stored_publication AS (
    SELECT d.trace, d.step, p.publication, p.authority_domain, p.root
    FROM delivery d
    JOIN publication_object p ON p.publication = d.object_id
    WHERE d.kind = 'publication'
), later_attestation AS (
    SELECT d.trace, d.step, a.publication, a.binding
    FROM delivery d
    JOIN attestation_object a ON a.attestation = d.object_id
    WHERE d.kind = 'attestation'
)
SELECT p.trace, p.publication, p.authority_domain, p.root, tr.trust_revision
FROM stored_publication p
JOIN later_attestation a
  ON a.trace = p.trace
 AND a.publication = p.publication
 AND a.step > p.step
JOIN trust_rule tr
  ON tr.trust_revision = 'trust-v1'
 AND tr.authority_domain = p.authority_domain
 AND tr.binding = a.binding
ORDER BY p.trace, p.publication;

