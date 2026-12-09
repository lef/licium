CREATE TABLE case_candidates (case_id TEXT NOT NULL, id TEXT NOT NULL, value TEXT NOT NULL, selected INTEGER NOT NULL);
INSERT INTO case_candidates VALUES
    ('case-a', 'identity/x', 'allowed-value', 1), ('case-a', 'identity/x', 'sentinel:unselected', 0),
    ('case-b', 'identity/x', 'allowed-value', 1), ('case-b', 'identity/x', 'sentinel:unselected', 0),
    ('case-c', 'identity/x', 'allowed-value', 1), ('case-c', 'identity/x', 'sentinel:unselected', 0);
CREATE TABLE case_traversal_signals (case_id TEXT NOT NULL, dangling INTEGER NOT NULL, cutoff INTEGER NOT NULL);
INSERT INTO case_traversal_signals VALUES ('case-a',0,0), ('case-b',0,0), ('case-c',1,0);
CREATE TABLE case_profile_signals (case_id TEXT NOT NULL, resolved INTEGER NOT NULL, conflict INTEGER NOT NULL);
INSERT INTO case_profile_signals VALUES ('case-a',1,0), ('case-b',0,0), ('case-c',1,0);
CREATE TABLE case_relations (case_id TEXT NOT NULL, from_id TEXT NOT NULL, to_id TEXT NOT NULL);
INSERT INTO case_relations VALUES
    ('case-a','identity/x','source/root'), ('case-b','identity/x','source/root'), ('case-c','identity/x','source/root');
CREATE TABLE case_inputs (case_id TEXT NOT NULL, snapshot_ref TEXT NOT NULL, profile_id TEXT NOT NULL, version TEXT NOT NULL, parameter_ref TEXT NOT NULL);
INSERT INTO case_inputs VALUES
    ('case-a','checkpoint/c3','profile/example','v1','purpose/login'),
    ('case-b','checkpoint/c3','profile/example','v-missing','purpose/login'),
    ('case-c','checkpoint/c3','profile/example','v1','purpose/login');
