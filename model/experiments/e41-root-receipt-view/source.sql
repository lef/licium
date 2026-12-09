CREATE TABLE root_required (
    root TEXT NOT NULL,
    member_kind TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root, member_kind, id, value)
);

CREATE TABLE root_present (
    root TEXT NOT NULL,
    member_kind TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root, member_kind, id, value)
);

CREATE TABLE receipt (
    receipt TEXT PRIMARY KEY,
    root TEXT NOT NULL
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

INSERT INTO root_required VALUES
    ('e41-r0', 'association', 'x', 'old'),
    ('e41-r1', 'association', 'x', 'new'),
    ('e41-rbroken', 'association', 'x', 'new'),
    ('e41-rbroken', 'association', 'x', 'partial-visible');

INSERT INTO root_present VALUES
    ('e41-r0', 'association', 'x', 'old'),
    ('e41-r1', 'association', 'x', 'new'),
    ('e41-rbroken', 'association', 'x', 'partial-visible');

INSERT INTO receipt VALUES ('receipt-r1', 'e41-r1');
INSERT INTO publication VALUES ('e41-p0', 'authority-main', 'e41-r0');
INSERT INTO attestation VALUES ('e41-a0', 'e41-p0', 'binding-valid');
INSERT INTO trust_rule VALUES ('trust-v1', 'authority-main', 'binding-valid');
INSERT INTO observation VALUES
    ('obs-after-write', 'trust-v1', 'identity-default', 'profile-value-v1', 'context-default');

