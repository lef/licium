SELECT observation, authority_domain, trust_revision, root
FROM accepted_by_observation
ORDER BY observation, authority_domain, root;

