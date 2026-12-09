CREATE TABLE root (root TEXT PRIMARY KEY);
CREATE TABLE root_parent (child TEXT NOT NULL, parent TEXT NOT NULL, PRIMARY KEY (child, parent));
CREATE TABLE state_object (object_id TEXT PRIMARY KEY, id TEXT NOT NULL, value TEXT NOT NULL);
CREATE TABLE root_member (root TEXT NOT NULL, object_id TEXT NOT NULL, PRIMARY KEY (root, object_id));
CREATE TABLE publication (publication TEXT PRIMARY KEY, authority_domain TEXT NOT NULL, root TEXT NOT NULL);
CREATE TABLE attestation (attestation TEXT PRIMARY KEY, publication TEXT NOT NULL, binding TEXT NOT NULL);
CREATE TABLE trust_rule (trust_revision TEXT NOT NULL, authority_domain TEXT NOT NULL, binding TEXT NOT NULL,
    PRIMARY KEY (trust_revision, authority_domain, binding));
CREATE TABLE transition_log (executor TEXT NOT NULL, step INTEGER NOT NULL, action TEXT NOT NULL,
    root TEXT NOT NULL, result TEXT NOT NULL, PRIMARY KEY (executor, step));
CREATE TABLE snapshot_head (executor TEXT NOT NULL, phase TEXT NOT NULL, authority_domain TEXT NOT NULL,
    trust_revision TEXT NOT NULL, root TEXT NOT NULL, PRIMARY KEY (executor, phase, authority_domain, root));
CREATE TABLE evaluation_input (executor TEXT NOT NULL, phase TEXT NOT NULL, trust_revision TEXT NOT NULL,
    profile_revision TEXT NOT NULL, PRIMARY KEY (executor, phase));

CREATE VIEW accepted_publication AS
SELECT pb.publication, pb.authority_domain, pb.root, tr.trust_revision
FROM publication pb
JOIN attestation a ON a.publication = pb.publication
JOIN trust_rule tr
  ON tr.authority_domain = pb.authority_domain
 AND tr.binding = a.binding;

CREATE VIEW trust_diagnostic AS
SELECT pb.publication, 'missing-or-unauthorized-attestation' AS code
FROM publication pb
WHERE NOT EXISTS (
    SELECT 1 FROM accepted_publication a WHERE a.publication = pb.publication
);

CREATE VIEW root_ancestor AS
WITH RECURSIVE ancestor(descendant, ancestor) AS (
    SELECT child, parent FROM root_parent
    UNION
    SELECT a.descendant, rp.parent
    FROM ancestor a JOIN root_parent rp ON rp.child = a.ancestor
)
SELECT descendant, ancestor FROM ancestor;

CREATE VIEW derived_head AS
SELECT a.authority_domain, a.trust_revision, a.root
FROM accepted_publication a
WHERE NOT EXISTS (
    SELECT 1
    FROM accepted_publication d
    JOIN root_ancestor ra ON ra.descendant = d.root AND ra.ancestor = a.root
    WHERE d.authority_domain = a.authority_domain
      AND d.trust_revision = a.trust_revision
);

CREATE VIEW state_view AS
SELECT rm.root, so.id, so.value
FROM root_member rm JOIN state_object so ON so.object_id = rm.object_id;

