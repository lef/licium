PRAGMA journal_mode=WAL;
PRAGMA foreign_keys=ON;

CREATE TABLE repository_meta (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);
INSERT INTO repository_meta VALUES ('layout','normalized');

CREATE TABLE object (
    object_id TEXT PRIMARY KEY,
    exact_representation TEXT NOT NULL,
    kind TEXT NOT NULL CHECK (kind IN ('bare','occurrence','retraction'))
);

CREATE TABLE bare_payload (
    object_id TEXT PRIMARY KEY REFERENCES object(object_id),
    id TEXT NOT NULL,
    value TEXT NOT NULL
);

CREATE TABLE occurrence_payload (
    object_id TEXT PRIMARY KEY REFERENCES object(object_id),
    occurrence_id TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL
);

CREATE TABLE retraction_payload (
    object_id TEXT PRIMARY KEY REFERENCES object(object_id),
    target_occurrence_id TEXT NOT NULL
);

CREATE VIEW logical_object AS
SELECT o.object_id,'bare' AS kind,'-' AS occurrence_id,p.id,p.value
FROM object o JOIN bare_payload p USING(object_id)
UNION ALL
SELECT o.object_id,'occurrence',p.occurrence_id,p.id,p.value
FROM object o JOIN occurrence_payload p USING(object_id)
UNION ALL
SELECT o.object_id,'retraction',p.target_occurrence_id,'-','-'
FROM object o JOIN retraction_payload p USING(object_id);

CREATE TABLE root (
    root_id TEXT PRIMARY KEY
);

CREATE TABLE root_edge (
    child_root TEXT NOT NULL REFERENCES root(root_id),
    parent_root TEXT NOT NULL REFERENCES root(root_id),
    edge_kind TEXT NOT NULL CHECK (edge_kind IN ('dependency','provenance')),
    PRIMARY KEY (child_root,parent_root,edge_kind)
);

CREATE TABLE root_object (
    root_id TEXT NOT NULL REFERENCES root(root_id),
    object_id TEXT NOT NULL REFERENCES object(object_id),
    ordinal INTEGER NOT NULL,
    PRIMARY KEY (root_id,object_id),
    UNIQUE (root_id,ordinal)
);

CREATE VIEW resolved_root_fact AS
SELECT ro.root_id,l.kind,l.occurrence_id,l.id,l.value
FROM root_object ro JOIN logical_object l USING(object_id);

CREATE TABLE current_root (
    scope TEXT PRIMARY KEY,
    root_id TEXT NOT NULL REFERENCES root(root_id)
);

CREATE TABLE publication_event (
    attempt_id TEXT PRIMARY KEY,
    scope TEXT NOT NULL,
    expected_root TEXT NOT NULL,
    new_root TEXT NOT NULL,
    result TEXT NOT NULL CHECK (result IN ('published','stale-expected')),
    actual_root TEXT NOT NULL
);

CREATE TABLE retention_pin (
    pin_name TEXT PRIMARY KEY,
    root_id TEXT NOT NULL REFERENCES root(root_id)
);

CREATE TABLE retention_event (
    sequence INTEGER PRIMARY KEY AUTOINCREMENT,
    action TEXT NOT NULL CHECK (action IN ('pin','forget')),
    pin_name TEXT NOT NULL,
    root_id TEXT NOT NULL
);

CREATE VIEW retained_root AS
WITH RECURSIVE retained(root_id) AS (
    SELECT root_id FROM current_root
    UNION
    SELECT root_id FROM retention_pin
    UNION
    SELECT e.parent_root FROM root_edge e JOIN retained r ON e.child_root=r.root_id
    WHERE e.edge_kind='dependency'
)
SELECT root_id FROM retained;

CREATE TABLE gc_run (
    run_id TEXT PRIMARY KEY,
    layout TEXT NOT NULL,
    deleted_roots INTEGER NOT NULL,
    deleted_objects INTEGER NOT NULL
);

CREATE TABLE gc_deletion (
    run_id TEXT NOT NULL REFERENCES gc_run(run_id),
    kind TEXT NOT NULL CHECK (kind IN ('root','object')),
    logical_id TEXT NOT NULL,
    PRIMARY KEY (run_id,kind,logical_id)
);

CREATE TABLE backup_event (
    backup_id TEXT PRIMARY KEY,
    layout TEXT NOT NULL,
    current_root TEXT,
    status TEXT NOT NULL CHECK (status IN ('pending','succeeded','failed'))
);
