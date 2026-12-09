CREATE TABLE replay_candidate(candidate TEXT PRIMARY KEY,source_pinned INT,definition_pinned INT,context_pinned INT,trust_pinned INT,time_pinned INT,profile_pinned INT,sufficient INT);
CREATE TABLE replay_value(executor_case TEXT,subject_id TEXT,value_kind TEXT,value TEXT,PRIMARY KEY(executor_case,subject_id,value_kind));
CREATE TABLE replay_relation(executor_case TEXT,subject_id TEXT,predicate TEXT,object_id TEXT,authority_ref TEXT,PRIMARY KEY(executor_case,subject_id,predicate));
CREATE TABLE substitution(candidate TEXT PRIMARY KEY,kind TEXT,difference_count INT);
CREATE TABLE unpinned_diagnostic(candidate TEXT PRIMARY KEY,diagnostic TEXT);
CREATE TABLE headset_evidence(kind TEXT PRIMARY KEY,purpose TEXT,disposition TEXT);
INSERT INTO replay_candidate VALUES
('r0-unpinned-source',0,0,0,0,0,0,0),('r1-root-only',1,0,0,0,0,0,0),('r2-root-latest-definition',1,0,0,0,0,0,0),('r3-explicit-definition',1,1,0,0,0,0,0),('r4-context-pinned',1,1,1,0,0,0,0),('r5-trust-pinned',1,1,1,1,0,0,0),('r6-data-inputs-pinned',1,1,1,1,1,0,0),('r7-semantics-pinned',1,1,1,1,1,1,1);
INSERT INTO replay_value VALUES('local-r7','person-a','operator-role','soc-analyst'),('peer-r7','person-a','operator-role','soc-analyst');
INSERT INTO replay_relation VALUES('local-r7','person-a','acts-for','company-a','incident-response'),('peer-r7','person-a','acts-for','company-a','incident-response');
INSERT INTO substitution VALUES
('r0-unpinned-source','source-state-substitution',1),('r1-root-only','definition-substitution',1),('r3-explicit-definition','context-substitution',1),('r4-context-pinned','trust-substitution',1),('r5-trust-pinned','evaluation-time-substitution',1),('r6-data-inputs-pinned','evaluation-semantics-substitution',1),('r7-semantics-pinned','no-substitution',0);
INSERT INTO unpinned_diagnostic VALUES
('r0-unpinned-source','missing-source-root-or-headset'),('r1-root-only','missing-definition-object'),('r3-explicit-definition','missing-context-bindings'),('r4-context-pinned','missing-trust-revision'),('r5-trust-pinned','missing-evaluation-time'),('r6-data-inputs-pinned','missing-evaluation-profile-revision');
INSERT INTO headset_evidence VALUES
('accepted-publication-evidence','audit-derivation','optional'),('headset-member-roots','semantic-replay','mandatory'),('headset-trust-revision','semantic-replay','mandatory'),('publication-observation','offline-diagnosis','optional');
