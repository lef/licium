INSERT INTO pairs (id, value) VALUES
    ('x', 'y'),
    ('y', 'payload');

-- This table is an upper-layer fixture, not a Licium Core column.
CREATE TABLE intended_interpretation (
    id    TEXT NOT NULL,
    value TEXT NOT NULL,
    kind  TEXT NOT NULL
);

INSERT INTO intended_interpretation (id, value, kind) VALUES
    ('x', 'y', 'ref');

