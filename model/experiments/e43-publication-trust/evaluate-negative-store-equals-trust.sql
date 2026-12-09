SELECT d.trace, p.publication, p.authority_domain, p.root, 'trust-v1'
FROM delivery d
JOIN publication_object p ON p.publication = d.object_id
WHERE d.kind = 'publication'
ORDER BY d.trace, p.publication;

