INSERT INTO pairs (id, value) VALUES
    ('self', 'self'),
    ('cycle2/a', 'cycle2/b'),
    ('cycle2/b', 'cycle2/a'),
    ('cycle3/a', 'cycle3/b'),
    ('cycle3/b', 'cycle3/c'),
    ('cycle3/c', 'cycle3/a'),
    ('path/start', 'path/middle'),
    ('path/middle', 'missing/node'),
    ('branch/start', 'branch/valid'),
    ('branch/start', 'branch/missing'),
    ('branch/valid', 'branch-payload'),
    ('spur/start', 'spur/middle'),
    ('spur/middle', 'spur/target'),
    ('spur/target', 'sensitive-value');

-- This is an upper-layer interpretation fixture, not a Core column.
CREATE TABLE reference_profile (
    id    TEXT NOT NULL,
    value TEXT NOT NULL,
    kind  TEXT NOT NULL
);

INSERT INTO reference_profile (id, value, kind) VALUES
    ('self', 'self', 'ref'),
    ('cycle2/a', 'cycle2/b', 'ref'),
    ('cycle2/b', 'cycle2/a', 'ref'),
    ('cycle3/a', 'cycle3/b', 'ref'),
    ('cycle3/b', 'cycle3/c', 'ref'),
    ('cycle3/c', 'cycle3/a', 'ref'),
    ('path/start', 'path/middle', 'ref'),
    ('path/middle', 'missing/node', 'ref'),
    ('branch/start', 'branch/valid', 'ref'),
    ('branch/start', 'branch/missing', 'ref'),
    ('branch/valid', 'branch-payload', 'literal'),
    ('spur/start', 'spur/middle', 'ref'),
    ('spur/middle', 'spur/target', 'literal'),
    ('spur/target', 'sensitive-value', 'literal');

