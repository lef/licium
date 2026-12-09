CREATE TABLE state_value (
    root_handle TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root_handle, id, value)
);
CREATE TABLE current_available (root_handle TEXT NOT NULL);
CREATE TABLE commit_receipt (
    receipt TEXT PRIMARY KEY,
    root_handle TEXT NOT NULL
);

INSERT INTO state_value VALUES ('r0', 'x', 'old');
INSERT INTO state_value VALUES ('r1', 'x', 'new');
INSERT INTO current_available VALUES ('r1');
INSERT INTO commit_receipt VALUES ('write-1', 'r1');
