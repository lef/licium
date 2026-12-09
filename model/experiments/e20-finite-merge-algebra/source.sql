CREATE TABLE e20_record (
    replica TEXT NOT NULL,
    record_id TEXT NOT NULL,
    kind TEXT NOT NULL,
    occurrence_id TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    delivery_id TEXT NOT NULL
);

INSERT INTO e20_record VALUES
    ('A', 'record-add-a', 'add', 'occ-a', 'x', 'y', 'delivery-a'),
    ('B', 'record-add-b', 'add', 'occ-b', 'x', 'y', 'delivery-b'),
    ('C', 'record-retract-a', 'retract', 'occ-a', 'x', 'y', 'delivery-c');

CREATE TABLE e20_path (
    path TEXT NOT NULL,
    reference_scope TEXT NOT NULL
);

INSERT INTO e20_path VALUES
    ('abc-left', 'ABC'), ('abc-right', 'ABC'),
    ('acb-left', 'ABC'), ('acb-right', 'ABC'),
    ('bac-left', 'ABC'), ('bac-right', 'ABC'),
    ('bca-left', 'ABC'), ('bca-right', 'ABC'),
    ('cab-left', 'ABC'), ('cab-right', 'ABC'),
    ('cba-left', 'ABC'), ('cba-right', 'ABC'),
    ('idempotent-a', 'A'),
    ('idempotent-b', 'B'),
    ('idempotent-c', 'C');

CREATE TABLE e20_path_input (
    path TEXT NOT NULL,
    input_position INTEGER NOT NULL,
    replica TEXT NOT NULL
);

INSERT INTO e20_path_input
SELECT path, 1, upper(substr(path, 1, 1))
FROM e20_path WHERE reference_scope = 'ABC'
UNION ALL
SELECT path, 2, upper(substr(path, 2, 1))
FROM e20_path WHERE reference_scope = 'ABC'
UNION ALL
SELECT path, 3, upper(substr(path, 3, 1))
FROM e20_path WHERE reference_scope = 'ABC';

INSERT INTO e20_path_input VALUES
    ('idempotent-a', 1, 'A'), ('idempotent-a', 2, 'A'),
    ('idempotent-b', 1, 'B'), ('idempotent-b', 2, 'B'),
    ('idempotent-c', 1, 'C'), ('idempotent-c', 2, 'C');
