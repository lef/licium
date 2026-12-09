CREATE TABLE e15_checkpoint_label (root_label TEXT, id TEXT, value TEXT);
CREATE TABLE e15_request (requested_root TEXT);

INSERT INTO e15_checkpoint_label VALUES
    ('r2', 'x', 'a'),
    ('r2', 'x', 'b'),
    ('r4', 'x', 'a'),
    ('r4', 'x', 'b'),
    ('r5', 'x', 'a'),
    ('r5', 'x', 'b'),
    ('r5', 'x', 'c');
INSERT INTO e15_request VALUES ('r3');
