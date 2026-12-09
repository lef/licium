CREATE TABLE e15_transition (seq INTEGER, op TEXT, id TEXT, value TEXT);
CREATE TABLE e15_request (requested_seq INTEGER);

INSERT INTO e15_transition VALUES
    (1, 'add', 'x', 'a'),
    (2, 'add', 'x', 'b'),
    (3, 'add', 'x', 'd'),
    (4, 'remove', 'x', 'd'),
    (5, 'add', 'x', 'c');
INSERT INTO e15_request VALUES (3);
