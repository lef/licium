CREATE TABLE snapshot_operations (
    seq INTEGER NOT NULL,
    op_id TEXT NOT NULL,
    action TEXT NOT NULL,
    target_op TEXT,
    id TEXT,
    value TEXT
);

INSERT INTO snapshot_operations VALUES
    (1, 'op-1', 'assert', NULL, 'x', 'y'),
    (2, 'op-2', 'assert', NULL, 'x', 'y'),
    (3, 'op-3', 'retract', 'op-1', NULL, NULL),
    (4, 'op-4', 'retract', 'op-2', NULL, NULL),
    (5, 'op-5', 'assert', NULL, 'x', 'y');

CREATE TABLE current_pairs (id TEXT NOT NULL, value TEXT NOT NULL);
INSERT INTO current_pairs VALUES ('x', 'y');

CREATE TABLE histories (
    history_id TEXT NOT NULL,
    seq INTEGER NOT NULL,
    action TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO histories VALUES
    ('history-a', 1, 'assert', 'x', 'y'),
    ('history-b', 1, 'assert', 'x', 'y'),
    ('history-b', 2, 'retract', 'x', 'y'),
    ('history-b', 3, 'assert', 'x', 'y');
