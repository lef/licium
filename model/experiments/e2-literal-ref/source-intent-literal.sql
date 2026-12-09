INSERT INTO pairs (id, value) VALUES
    ('x', 'y'),
    ('y', 'payload');

-- The Core pairs above are byte-identical to source-intent-relation.sql.
CREATE TABLE intended_interpretation (
    id    TEXT NOT NULL,
    value TEXT NOT NULL,
    kind  TEXT NOT NULL
);

INSERT INTO intended_interpretation (id, value, kind) VALUES
    ('x', 'y', 'literal');

