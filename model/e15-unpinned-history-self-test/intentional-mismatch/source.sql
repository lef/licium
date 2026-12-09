CREATE TABLE e15_negative_current (root_label TEXT, id TEXT, value TEXT);
CREATE TABLE e15_negative_request (requested_root TEXT);
INSERT INTO e15_negative_current VALUES
    ('r5', 'x', 'a'), ('r5', 'x', 'b'), ('r5', 'x', 'c');
INSERT INTO e15_negative_request VALUES ('r3');
