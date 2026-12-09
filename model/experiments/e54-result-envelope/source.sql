CREATE TABLE envelope_candidate(id TEXT PRIMARY KEY,status INT,values_s INT,relations_s INT,source_s INT,inputs_s INT,conflict_s INT,provenance_s INT);
CREATE TABLE result_case(id TEXT PRIMARY KEY,status TEXT,source_kind TEXT,source_ref TEXT,has_values INT,has_relations INT,has_conflict INT,has_diagnostics INT);
CREATE TABLE evaluation_request(case_id TEXT PRIMARY KEY,context_ref TEXT,definition_ref TEXT,profile_ref TEXT,evaluation_time TEXT,trust_ref TEXT);
CREATE TABLE conflict_fact(case_id TEXT,root_id TEXT,subject_id TEXT,predicate TEXT,object_value TEXT,effect TEXT,PRIMARY KEY(case_id,root_id));
CREATE TABLE field_justification(field TEXT PRIMARY KEY,requiring_case TEXT,omission_effect TEXT,disposition TEXT);
CREATE TABLE secret(value TEXT PRIMARY KEY);
INSERT INTO envelope_candidate VALUES
('i1-values-only',0,1,0,0,0,0,0),('i2-values-relations',0,1,1,0,0,0,0),('i3-status-diagnostics',1,1,1,0,0,0,0),('i4-source-evidence',1,1,1,1,0,0,0),('i5-replay-inputs',1,1,1,1,1,0,0),('i6-optional-evidence',1,1,1,1,1,1,1);
INSERT INTO result_case VALUES
('complete','complete','root','r-complete',1,1,0,0),
('concurrent-heads','conflict','headset','r-grant,r-retract',0,0,1,1),
('context-unsatisfied','context-unsatisfied','root','r-complete',0,0,0,1),
('definition-invalid','definition-invalid','root','r-complete',0,0,0,1),
('forbidden-selection','forbidden','root','r-complete',0,0,0,1),
('incomplete-source','incomplete','root','r-incomplete',0,0,0,1),
('no-matching-values','complete-empty','root','r-complete',0,0,0,0),
('rejected-by-trust','rejected-by-trust','root','r-complete',0,0,0,1),
('unavailable-source','unavailable','root','r-missing',0,0,0,1);
INSERT INTO evaluation_request VALUES
('complete','ctx-ops-bindings','def-ops-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('concurrent-heads','ctx-ops-bindings','def-require-single-head-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('context-unsatisfied','ctx-missing-audience','def-ops-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('definition-invalid','ctx-ops-bindings','def-invalid','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('forbidden-selection','ctx-consumer-bindings','def-forbidden-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('incomplete-source','ctx-ops-bindings','def-ops-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('no-matching-values','ctx-ops-bindings','def-no-match-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1'),
('rejected-by-trust','ctx-ops-bindings','def-ops-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-rejected-r1'),
('unavailable-source','ctx-ops-bindings','def-ops-r1','eval-profile-r1','2026-07-17T15:00:00+09:00','trust-r1');
INSERT INTO conflict_fact VALUES('concurrent-heads','r-grant','agent-a','delegated-authority','inspect-alert','grant'),('concurrent-heads','r-retract','agent-a','delegated-authority','inspect-alert','retract');
INSERT INTO field_justification VALUES
('conflict-evidence','concurrent-heads','cannot-locate-conflicting-facts','optional-section'),('context-bindings','context-substitution','cannot-replay-context','mandatory-ref'),('definition','definition-substitution','cannot-replay-selection','mandatory-ref'),('diagnostics','unavailable-source','cannot-distinguish-failure','diagnostic-only'),('evaluation-profile','evaluation-semantics-substitution','cannot-replay-semantics','mandatory-ref'),('evaluation-time','time-dependent-delegation','cannot-replay-validity','mandatory-ref'),('provenance','audit-required','cannot-explain-source','optional-section'),('source-root-or-headset','root-substitution','cannot-replay-state','mandatory-ref'),('status','empty-result','cannot-distinguish-empty-from-failure','mandatory-ref'),('trust-revision','trust-substitution','cannot-replay-acceptance','mandatory-ref');
INSERT INTO secret VALUES('must-not-leak-envelope-secret');
