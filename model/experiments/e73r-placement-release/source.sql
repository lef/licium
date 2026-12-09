CREATE TABLE e73r_root (
    root_id TEXT NOT NULL PRIMARY KEY,
    parent_root_id TEXT
);

CREATE TABLE e73r_canonical_object (
    root_id TEXT NOT NULL,
    object_id TEXT NOT NULL
);

CREATE TABLE e73r_witness (
    witness_id TEXT NOT NULL PRIMARY KEY,
    root_id TEXT NOT NULL,
    witness_type TEXT NOT NULL,
    witness_state TEXT NOT NULL
);

CREATE TABLE e73r_conflict (
    conflict_id TEXT NOT NULL PRIMARY KEY,
    root_id TEXT NOT NULL,
    conflict_state TEXT NOT NULL
);

CREATE TABLE e73r_publication (
    publication_id TEXT NOT NULL PRIMARY KEY,
    root_id TEXT NOT NULL,
    publication_state TEXT NOT NULL
);

CREATE TABLE e73r_forget_event (
    event_id TEXT NOT NULL PRIMARY KEY,
    root_id TEXT NOT NULL,
    event_state TEXT NOT NULL
);

CREATE TABLE e73r_archive (
    archive_id TEXT NOT NULL PRIMARY KEY,
    root_id TEXT NOT NULL,
    archive_state TEXT NOT NULL
);

CREATE TABLE e73r_policy_phase (
    phase TEXT NOT NULL PRIMARY KEY,
    release_window_open INTEGER NOT NULL
);

INSERT INTO e73r_root VALUES
    ('r-current', NULL),
    ('r-pin', 'r-current'),
    ('r-read', 'r-current'),
    ('r-backup', 'r-current'),
    ('r-audit', 'r-current'),
    ('r-conflict', 'r-current'),
    ('r-resolved', 'r-current'),
    ('r-inflight', 'r-current'),
    ('r-forgotten', 'r-current'),
    ('r-unverified', 'r-current');

INSERT INTO e73r_canonical_object VALUES
    ('r-current', 'obj-alpha'),
    ('r-current', 'obj-beta'),
    ('r-pin', 'obj-gamma'),
    ('r-read', 'obj-delta'),
    ('r-backup', 'obj-epsilon'),
    ('r-audit', 'obj-zeta'),
    ('r-conflict', 'obj-eta'),
    ('r-resolved', 'obj-theta'),
    ('r-inflight', 'obj-iota'),
    ('r-forgotten', 'obj-kappa'),
    ('r-unverified', 'obj-lambda');

INSERT INTO e73r_witness VALUES
    ('w-current', 'r-current', 'current', 'active'),
    ('w-pin', 'r-pin', 'pinned', 'active'),
    ('w-read', 'r-read', 'read_grace', 'active'),
    ('w-backup', 'r-backup', 'backup_hold', 'active'),
    ('w-audit', 'r-audit', 'audit_hold', 'active'),
    ('w-released', 'r-resolved', 'pinned', 'released');

INSERT INTO e73r_conflict VALUES
    ('conflict-1', 'r-conflict', 'unresolved'),
    ('conflict-2', 'r-resolved', 'resolved');

INSERT INTO e73r_publication VALUES
    ('publication-1', 'r-inflight', 'pending'),
    ('publication-2', 'r-resolved', 'accepted');

INSERT INTO e73r_forget_event VALUES
    ('forget-audit', 'r-audit', 'accepted'),
    ('forget-root', 'r-forgotten', 'accepted');

INSERT INTO e73r_archive VALUES
    ('archive-audit', 'r-audit', 'verified'),
    ('archive-backup', 'r-backup', 'verified'),
    ('archive-forgotten', 'r-forgotten', 'verified'),
    ('archive-unverified', 'r-unverified', 'unverified');

INSERT INTO e73r_policy_phase VALUES
    ('before', 0),
    ('boundary', 0),
    ('after', 1);

CREATE VIEW e73r_placement_decisions AS
WITH protection AS (
    SELECT root_id, witness_type AS reason
    FROM e73r_witness
    WHERE witness_state = 'active'
    UNION ALL
    SELECT root_id, 'unresolved-conflict'
    FROM e73r_conflict
    WHERE conflict_state = 'unresolved'
    UNION ALL
    SELECT root_id, 'pending-publication'
    FROM e73r_publication
    WHERE publication_state = 'pending'
),
cases AS (
    SELECT 'after' AS phase, f.root_id
    FROM e73r_forget_event f
    JOIN e73r_canonical_object o ON o.root_id = f.root_id
    WHERE f.event_state = 'accepted'
    GROUP BY f.root_id
    UNION ALL
    SELECT pp.phase, f.root_id
    FROM e73r_policy_phase pp
    JOIN e73r_forget_event f ON f.event_id = 'forget-root'
    JOIN e73r_canonical_object o ON o.root_id = f.root_id
    WHERE f.event_state = 'accepted'
      AND pp.phase IN ('before', 'boundary')
    GROUP BY pp.phase, f.root_id
    UNION ALL SELECT 'after', 'r-conflict'
    UNION ALL SELECT 'after', 'r-inflight'
    UNION ALL SELECT 'after', 'r-unverified'
),
decision_input AS (
    SELECT
        c.phase,
        c.root_id,
        pp.release_window_open,
        MIN(p.reason) AS protection_reason,
        MAX(CASE WHEN a.archive_state = 'verified' THEN 1 ELSE 0 END) AS verified_archive,
        MAX(CASE WHEN a.archive_state = 'unverified' THEN 1 ELSE 0 END) AS unverified_archive
    FROM cases c
    JOIN e73r_policy_phase pp ON pp.phase = c.phase
    LEFT JOIN protection p ON p.root_id = c.root_id
    LEFT JOIN e73r_archive a ON a.root_id = c.root_id
    GROUP BY c.phase, c.root_id, pp.release_window_open
)
SELECT
    phase,
    root_id,
    CASE
        WHEN protection_reason IS NOT NULL THEN 'retain'
        WHEN release_window_open = 0 THEN 'retain'
        WHEN verified_archive = 0 THEN 'retain'
        ELSE 'release-eligible'
    END AS decision,
    CASE
        WHEN protection_reason IS NOT NULL THEN protection_reason
        WHEN release_window_open = 0 THEN 'policy-window'
        WHEN verified_archive = 0 AND unverified_archive = 1 THEN 'archive-unverified'
        WHEN verified_archive = 0 THEN 'archive-missing'
        ELSE '-'
    END AS blocker
FROM decision_input;
