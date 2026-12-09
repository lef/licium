INSERT INTO pairs (id, value) VALUES
    ('human/alice', 'employee:E-1007'),
    ('human/alice', 'shared-value'),
    ('human/alice', 'sentinel:human-secret'),
    ('human/bob', 'shared-value');

CREATE TABLE selection_profile (
    id       TEXT NOT NULL,
    value    TEXT NOT NULL,
    selected INTEGER NOT NULL
);

INSERT INTO selection_profile (id, value, selected) VALUES
    ('human/alice', 'employee:E-1007', 1),
    ('human/alice', 'shared-value', 1),
    ('human/alice', 'sentinel:human-secret', 0),
    ('human/bob', 'shared-value', 1);

CREATE TABLE provenance (
    id         TEXT NOT NULL,
    value      TEXT NOT NULL,
    source_ref TEXT NOT NULL
);

INSERT INTO provenance (id, value, source_ref) VALUES
    ('human/alice', 'employee:E-1007', 'source:hr'),
    ('human/alice', 'shared-value', 'source:shared-registry'),
    ('human/bob', 'shared-value', 'source:shared-registry');

CREATE TABLE reference_profile (
    id    TEXT NOT NULL,
    value TEXT NOT NULL,
    kind  TEXT NOT NULL
);

