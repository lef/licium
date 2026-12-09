CREATE TABLE e73_root (
    root_id TEXT NOT NULL PRIMARY KEY,
    root_label TEXT NOT NULL,
    policy_id TEXT NOT NULL
);

CREATE TABLE e73_root_witness (
    root_id TEXT NOT NULL,
    witness_type TEXT NOT NULL,
    witness_state TEXT NOT NULL
);

CREATE TABLE e73_root_object (
    root_id TEXT NOT NULL,
    object_id TEXT NOT NULL
);

CREATE TABLE e73_policy (
    policy_id TEXT NOT NULL PRIMARY KEY,
    policy_label TEXT NOT NULL
);

CREATE TABLE e73_policy_allow (
    policy_id TEXT NOT NULL,
    witness_type TEXT NOT NULL
);

CREATE TABLE e73_publication (
    publication_id TEXT NOT NULL,
    root_id TEXT NOT NULL,
    publication_state TEXT NOT NULL
);

INSERT INTO e73_policy VALUES
    ('p-current-only', 'current-and-core'),
    ('p-full', 'all-supported-retention');

INSERT INTO e73_policy_allow VALUES
    ('p-current-only', 'current'),
    ('p-current-only', 'pinned'),
    ('p-current-only', 'conflict'),
    ('p-current-only', 'inflight'),
    ('p-full', 'current'),
    ('p-full', 'pinned'),
    ('p-full', 'read_grace'),
    ('p-full', 'backup_hold'),
    ('p-full', 'audit_hold'),
    ('p-full', 'conflict'),
    ('p-full', 'inflight');

INSERT INTO e73_root VALUES
    ('r-current', 'current-root', 'p-full'),
    ('r-pinned', 'pinned-root', 'p-full'),
    ('r-read', 'read-grace-root', 'p-full'),
    ('r-backup', 'backup-hold-root', 'p-full'),
    ('r-audit', 'audit-hold-root', 'p-full'),
    ('r-conflict', 'conflict-root', 'p-full'),
    ('r-inflight', 'inflight-root', 'p-full'),
    ('r-lost', 'forgotten-root', 'p-full'),
    ('r-lost2', 'forgotten-root-2', 'p-full');

INSERT INTO e73_root_witness VALUES
    ('r-current', 'current', 'active'),
    ('r-pinned', 'pinned', 'active'),
    ('r-read', 'read_grace', 'active'),
    ('r-backup', 'backup_hold', 'active'),
    ('r-audit', 'audit_hold', 'active'),
    ('r-conflict', 'conflict', 'active'),
    ('r-inflight', 'inflight', 'active');

INSERT INTO e73_root_object VALUES
    ('r-current', 'obj-alpha'),
    ('r-current', 'obj-beta'),
    ('r-pinned', 'obj-beta'),
    ('r-pinned', 'obj-gamma'),
    ('r-read', 'obj-gamma'),
    ('r-read', 'obj-delta'),
    ('r-backup', 'obj-epsilon'),
    ('r-backup', 'obj-zeta'),
    ('r-audit', 'obj-zeta'),
    ('r-audit', 'obj-eta'),
    ('r-conflict', 'obj-eta'),
    ('r-conflict', 'obj-theta'),
    ('r-inflight', 'obj-iota'),
    ('r-lost', 'obj-kappa'),
    ('r-lost', 'obj-alpha'),
    ('r-lost2', 'obj-lambda');

INSERT INTO e73_publication VALUES
    ('pub-inflight', 'r-inflight', 'pending'),
    ('pub-conflict', 'r-conflict', 'unresolved');
