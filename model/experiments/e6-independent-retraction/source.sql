CREATE TABLE operations (
    seq INTEGER NOT NULL,
    op_id TEXT NOT NULL,
    source_id TEXT NOT NULL,
    action TEXT NOT NULL,
    target_op TEXT,
    id TEXT,
    value TEXT
);

INSERT INTO operations VALUES
    (1, 'op-1', 'source-a', 'assert', NULL, 'x', 'y'),
    (2, 'op-2', 'source-b', 'assert', NULL, 'x', 'y'),
    (3, 'op-3', 'source-a', 'retract', 'op-1', NULL, NULL),
    (4, 'op-4', 'source-b', 'retract', 'op-2', NULL, NULL),
    (5, 'op-5', 'source-a', 'assert', NULL, 'x', 'y');

CREATE TABLE same_source_count_events (
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    source_id TEXT NOT NULL,
    delta INTEGER NOT NULL
);

INSERT INTO same_source_count_events VALUES
    ('x', 'y', 'source-a', 1),
    ('x', 'y', 'source-a', 1),
    ('x', 'y', 'source-a', -1);

CREATE TABLE same_source_operations (
    seq INTEGER NOT NULL,
    op_id TEXT NOT NULL,
    action TEXT NOT NULL,
    target_op TEXT,
    id TEXT,
    value TEXT,
    source_id TEXT
);

INSERT INTO same_source_operations VALUES
    (1, 'assert-1', 'assert', NULL, 'x', 'y', 'source-a'),
    (2, 'assert-2', 'assert', NULL, 'x', 'y', 'source-a'),
    (3, 'retract-1', 'retract', 'assert-1', NULL, NULL, 'source-a');

CREATE TABLE invalid_requests (
    request_id TEXT NOT NULL,
    request_kind TEXT NOT NULL,
    target_op TEXT
);

INSERT INTO invalid_requests VALUES
    ('request-missing', 'targeted', 'op-missing'),
    ('request-double', 'targeted', 'op-1'),
    ('request-duplicate', 'targeted', 'op-2'),
    ('request-pair-only', 'pair-only', NULL);
