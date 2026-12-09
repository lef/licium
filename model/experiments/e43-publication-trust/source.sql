CREATE TABLE delivery (
    trace TEXT NOT NULL,
    step INTEGER NOT NULL,
    kind TEXT NOT NULL,
    object_id TEXT NOT NULL,
    PRIMARY KEY (trace, step)
);

CREATE TABLE publication_object (
    publication TEXT PRIMARY KEY,
    authority_domain TEXT NOT NULL,
    root TEXT NOT NULL
);

CREATE TABLE attestation_object (
    attestation TEXT PRIMARY KEY,
    publication TEXT NOT NULL,
    binding TEXT NOT NULL
);

CREATE TABLE trust_rule (
    trust_revision TEXT NOT NULL,
    authority_domain TEXT NOT NULL,
    binding TEXT NOT NULL,
    PRIMARY KEY (trust_revision, authority_domain, binding)
);

INSERT INTO publication_object VALUES
    ('e43-p-valid', 'authority-main', 'e43-r1'),
    ('e43-p-unsigned', 'authority-main', 'e43-r2'),
    ('e43-p-untrusted', 'authority-main', 'e43-r3');

INSERT INTO attestation_object VALUES
    ('e43-a-valid', 'e43-p-valid', 'binding-valid'),
    ('e43-a-untrusted', 'e43-p-untrusted', 'binding-unknown');

INSERT INTO trust_rule VALUES ('trust-v1', 'authority-main', 'binding-valid');

INSERT INTO delivery VALUES
    ('attestation-first', 1, 'attestation', 'e43-a-valid'),
    ('attestation-first', 2, 'publication', 'e43-p-valid'),
    ('attestation-first', 3, 'publication', 'e43-p-unsigned'),
    ('attestation-first', 4, 'attestation', 'e43-a-untrusted'),
    ('attestation-first', 5, 'publication', 'e43-p-untrusted'),
    ('publication-first', 1, 'publication', 'e43-p-valid'),
    ('publication-first', 2, 'attestation', 'e43-a-valid'),
    ('publication-first', 3, 'publication', 'e43-p-unsigned'),
    ('publication-first', 4, 'publication', 'e43-p-untrusted'),
    ('publication-first', 5, 'attestation', 'e43-a-untrusted');

