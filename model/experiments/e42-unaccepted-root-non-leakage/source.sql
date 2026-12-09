CREATE TABLE root_state (
    root TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    complete INTEGER NOT NULL,
    PRIMARY KEY (root, id, value)
);

CREATE TABLE publication (
    publication TEXT PRIMARY KEY,
    authority_domain TEXT NOT NULL,
    root TEXT NOT NULL
);

CREATE TABLE attestation (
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

CREATE TABLE observation (
    observation TEXT PRIMARY KEY,
    trust_revision TEXT NOT NULL,
    identity_definition TEXT NOT NULL,
    profile_revision TEXT NOT NULL,
    context_selector TEXT NOT NULL
);

INSERT INTO root_state VALUES
    ('e42-r0', 'x', 'public-value', 1),
    ('e42-r-private-unpublished', 'x', 'must-not-leak-unpublished', 1),
    ('e42-r-private-unaccepted', 'x', 'must-not-leak-unaccepted', 1);

INSERT INTO publication VALUES
    ('e42-p0', 'authority-main', 'e42-r0'),
    ('e42-p-private', 'authority-main', 'e42-r-private-unaccepted');

INSERT INTO attestation VALUES
    ('e42-a0', 'e42-p0', 'binding-valid'),
    ('e42-a-private', 'e42-p-private', 'binding-unknown');

INSERT INTO trust_rule VALUES ('trust-v1', 'authority-main', 'binding-valid');

INSERT INTO observation VALUES
    ('obs-explicit', 'trust-v1', 'identity-default', 'profile-value-v1', 'context-default'),
    ('obs-published', 'trust-v1', 'identity-default', 'profile-value-v1', 'context-default');

