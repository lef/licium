INSERT INTO pairs (id, value) VALUES
    ('runtime/run-42', 'image:sha256:1111'),
    ('runtime/run-42', 'session:session-88'),
    ('runtime/run-42', 'sentinel:nhi-debug-log');

CREATE TABLE selection_profile (
    id       TEXT NOT NULL,
    value    TEXT NOT NULL,
    selected INTEGER NOT NULL
);

INSERT INTO selection_profile (id, value, selected) VALUES
    ('runtime/run-42', 'image:sha256:1111', 1),
    ('runtime/run-42', 'session:session-88', 1),
    ('runtime/run-42', 'sentinel:nhi-debug-log', 0);

CREATE TABLE provenance (
    id         TEXT NOT NULL,
    value      TEXT NOT NULL,
    source_ref TEXT NOT NULL
);

INSERT INTO provenance (id, value, source_ref) VALUES
    ('runtime/run-42', 'image:sha256:1111', 'source:build-attestation'),
    ('runtime/run-42', 'session:session-88', 'source:runtime-observation');

CREATE TABLE reference_profile (
    id    TEXT NOT NULL,
    value TEXT NOT NULL,
    kind  TEXT NOT NULL
);

