CREATE TABLE root (
    root TEXT PRIMARY KEY
);

CREATE TABLE root_parent (
    child TEXT NOT NULL,
    parent TEXT NOT NULL,
    PRIMARY KEY (child, parent)
);

CREATE TABLE state_object (
    object_id TEXT PRIMARY KEY,
    id TEXT NOT NULL,
    value TEXT NOT NULL
);

CREATE TABLE root_member (
    root TEXT NOT NULL,
    object_id TEXT NOT NULL,
    PRIMARY KEY (root, object_id)
);

CREATE TABLE publication (
    publication TEXT PRIMARY KEY,
    authority_domain TEXT NOT NULL,
    root TEXT NOT NULL
);

CREATE TABLE attestation (
    attestation TEXT PRIMARY KEY,
    publication TEXT NOT NULL,
    binding TEXT NOT NULL
);

CREATE TABLE trust_rule (
    trust_revision TEXT NOT NULL,
    authority_domain TEXT NOT NULL,
    binding TEXT NOT NULL,
    PRIMARY KEY (trust_revision, authority_domain, binding)
);

CREATE TABLE peer_meta (
    peer TEXT PRIMARY KEY
);

CREATE TABLE observation_meta (
    observation TEXT PRIMARY KEY
);

CREATE TABLE exchange_object (
    sender TEXT NOT NULL,
    receiver TEXT NOT NULL,
    kind TEXT NOT NULL,
    object_id TEXT NOT NULL,
    PRIMARY KEY (sender, receiver, kind, object_id)
);

CREATE VIEW accepted_publication AS
SELECT pb.publication, pb.authority_domain, pb.root, tr.trust_revision
FROM publication pb
JOIN attestation a ON a.publication = pb.publication
JOIN trust_rule tr
  ON tr.authority_domain = pb.authority_domain
 AND tr.binding = a.binding;

CREATE VIEW root_ancestor AS
WITH RECURSIVE ancestor(descendant, ancestor) AS (
    SELECT child, parent FROM root_parent
    UNION
    SELECT a.descendant, rp.parent
    FROM ancestor a
    JOIN root_parent rp ON rp.child = a.ancestor
)
SELECT descendant, ancestor FROM ancestor;

CREATE VIEW derived_head AS
SELECT a.authority_domain, a.trust_revision, a.root
FROM accepted_publication a
WHERE NOT EXISTS (
    SELECT 1
    FROM accepted_publication d
    JOIN root_ancestor ra
      ON ra.descendant = d.root
     AND ra.ancestor = a.root
    WHERE d.authority_domain = a.authority_domain
      AND d.trust_revision = a.trust_revision
);

