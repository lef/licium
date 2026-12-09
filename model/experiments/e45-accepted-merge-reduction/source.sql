CREATE TABLE observation (
    observation TEXT PRIMARY KEY,
    ordinal INTEGER NOT NULL,
    trust_revision TEXT NOT NULL
);

CREATE TABLE root (
    root TEXT PRIMARY KEY,
    available_from INTEGER NOT NULL
);

CREATE TABLE root_parent (
    child TEXT NOT NULL,
    parent TEXT NOT NULL,
    PRIMARY KEY (child, parent)
);

CREATE TABLE root_state (
    root TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root, id, value)
);

CREATE TABLE publication (
    publication TEXT PRIMARY KEY,
    authority_domain TEXT NOT NULL,
    root TEXT NOT NULL,
    available_from INTEGER NOT NULL
);

CREATE TABLE attestation (
    attestation TEXT PRIMARY KEY,
    publication TEXT NOT NULL,
    binding TEXT NOT NULL,
    available_from INTEGER NOT NULL
);

CREATE TABLE trust_rule (
    trust_revision TEXT NOT NULL,
    authority_domain TEXT NOT NULL,
    binding TEXT NOT NULL,
    PRIMARY KEY (trust_revision, authority_domain, binding)
);

INSERT INTO observation VALUES
    ('before-r3', 1, 'trust-v1'),
    ('root-stored', 2, 'trust-v1'),
    ('publication-stored', 3, 'trust-v1'),
    ('after-accepted', 4, 'trust-v1');

INSERT INTO root VALUES
    ('e45-r1', 1),
    ('e45-r2', 1),
    ('e45-r3', 2),
    ('e45-rother', 4);

INSERT INTO root_parent VALUES
    ('e45-r3', 'e45-r1'),
    ('e45-r3', 'e45-r2'),
    ('e45-rother', 'e45-r3');

INSERT INTO root_state VALUES
    ('e45-r1', 'x', 'value-a'),
    ('e45-r2', 'x', 'value-b'),
    ('e45-r3', 'x', 'merged-value'),
    ('e45-rother', 'x', 'other-value');

INSERT INTO publication VALUES
    ('e45-p1', 'authority-main', 'e45-r1', 1),
    ('e45-p2', 'authority-main', 'e45-r2', 1),
    ('e45-p3', 'authority-main', 'e45-r3', 3),
    ('e45-pother', 'authority-other', 'e45-rother', 4);

INSERT INTO attestation VALUES
    ('e45-a1', 'e45-p1', 'binding-valid', 1),
    ('e45-a2', 'e45-p2', 'binding-valid', 1),
    ('e45-a3', 'e45-p3', 'binding-valid', 4),
    ('e45-aother', 'e45-pother', 'binding-valid', 4);

INSERT INTO trust_rule VALUES
    ('trust-v1', 'authority-main', 'binding-valid'),
    ('trust-v1', 'authority-other', 'binding-valid');

CREATE VIEW root_ancestor AS
WITH RECURSIVE ancestor(descendant, ancestor) AS (
    SELECT child, parent FROM root_parent
    UNION
    SELECT a.descendant, rp.parent
    FROM ancestor a
    JOIN root_parent rp ON rp.child = a.ancestor
)
SELECT descendant, ancestor FROM ancestor;

CREATE VIEW accepted_by_observation AS
SELECT
    o.observation,
    pb.publication,
    pb.authority_domain,
    pb.root,
    tr.trust_revision
FROM observation o
JOIN publication pb ON pb.available_from <= o.ordinal
JOIN root r ON r.root = pb.root AND r.available_from <= o.ordinal
JOIN attestation a
  ON a.publication = pb.publication
 AND a.available_from <= o.ordinal
JOIN trust_rule tr
  ON tr.trust_revision = o.trust_revision
 AND tr.authority_domain = pb.authority_domain
 AND tr.binding = a.binding;

CREATE VIEW head_by_observation AS
SELECT a.observation, a.authority_domain, a.trust_revision, a.root
FROM accepted_by_observation a
WHERE NOT EXISTS (
    SELECT 1
    FROM accepted_by_observation d
    JOIN root_ancestor ra
      ON ra.descendant = d.root
     AND ra.ancestor = a.root
    WHERE d.observation = a.observation
      AND d.authority_domain = a.authority_domain
      AND d.trust_revision = a.trust_revision
);

