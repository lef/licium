CREATE TABLE known_root (
    root TEXT PRIMARY KEY
);

CREATE TABLE root_parent (
    child TEXT NOT NULL,
    parent TEXT NOT NULL,
    PRIMARY KEY (child, parent)
);

CREATE TABLE current_head (
    root TEXT PRIMARY KEY
);

CREATE TABLE publication (
    publication TEXT PRIMARY KEY,
    proposed_root TEXT NOT NULL
);

CREATE TABLE publication_observed_head (
    publication TEXT NOT NULL,
    observed_head TEXT NOT NULL,
    PRIMARY KEY (publication, observed_head)
);

INSERT INTO known_root VALUES
    ('e47-r1'), ('e47-r2'), ('e47-r3'), ('e47-r4');

INSERT INTO root_parent VALUES
    ('e47-r3', 'e47-r1'),
    ('e47-r4', 'e47-r1');

INSERT INTO current_head VALUES ('e47-r1'), ('e47-r2');

INSERT INTO publication VALUES
    ('e47-p-aware', 'e47-r3'),
    ('e47-p-unaware', 'e47-r3'),
    ('e47-p-unverifiable', 'e47-r4');

INSERT INTO publication_observed_head VALUES
    ('e47-p-aware', 'e47-r1'),
    ('e47-p-aware', 'e47-r2'),
    ('e47-p-unaware', 'e47-r1'),
    ('e47-p-unverifiable', 'e47-r1'),
    ('e47-p-unverifiable', 'e47-r-missing');

