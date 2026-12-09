SELECT d.trace, a.attestation, a.publication, a.binding
FROM delivery d
JOIN attestation_object a ON a.attestation = d.object_id
WHERE d.kind = 'attestation'
ORDER BY d.trace, a.attestation;

