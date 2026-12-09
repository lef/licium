SELECT p.publication, p.proposed_root, o.observed_head
FROM publication p
JOIN publication_observed_head o ON o.publication = p.publication
ORDER BY p.publication, o.observed_head;

