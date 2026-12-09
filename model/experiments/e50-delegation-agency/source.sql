CREATE TABLE object_field(object_id TEXT, field_name TEXT, value_ref TEXT, PRIMARY KEY(object_id,field_name,value_ref));
CREATE TABLE delegation_observation(delegation_id TEXT PRIMARY KEY, evaluation_time TEXT, scope TEXT, audience TEXT);
CREATE TABLE attestation(delegation_id TEXT PRIMARY KEY, attestation_id TEXT);
CREATE TABLE retraction(target_delegation_id TEXT PRIMARY KEY, retraction_id TEXT);
CREATE TABLE evaluation_case(case_id TEXT PRIMARY KEY, delegation_id TEXT UNIQUE);

INSERT INTO object_field VALUES
('delegation-accountant','authority','tax-filing'),('delegation-accountant','constraint','fiscal-2026'),('delegation-accountant','delegatee','accountant-a'),('delegation-accountant','delegator','company-a'),('delegation-accountant','lineage','lineage-accountant'),('delegation-accountant','required-audience','tax-authority'),('delegation-accountant','revision','revision-accountant-1'),('delegation-accountant','scope','fiscal-2026'),('delegation-accountant','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-agent','authority','inspect-alert'),('delegation-agent','constraint','case-17'),('delegation-agent','delegatee','agent-a'),('delegation-agent','delegator','operator-a'),('delegation-agent','lineage','lineage-agent'),('delegation-agent','required-audience','soc-console'),('delegation-agent','revision','revision-agent-1'),('delegation-agent','scope','case-17'),('delegation-agent','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-expired','authority','inspect-alert'),('delegation-expired','constraint','case-old'),('delegation-expired','delegatee','agent-old'),('delegation-expired','delegator','operator-a'),('delegation-expired','lineage','lineage-agent-old'),('delegation-expired','required-audience','soc-console'),('delegation-expired','revision','revision-agent-old-1'),('delegation-expired','scope','case-old'),('delegation-expired','valid-until','2025-12-31T23:59:59+09:00'),
('delegation-guardian','authority','healthcare'),('delegation-guardian','constraint','daytime'),('delegation-guardian','delegatee','guardian-a'),('delegation-guardian','delegator','child-a'),('delegation-guardian','lineage','lineage-guardian'),('delegation-guardian','required-audience','hospital-a'),('delegation-guardian','revision','revision-guardian-1'),('delegation-guardian','scope','child-a'),('delegation-guardian','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-missing-evidence','authority','read-secret'),('delegation-missing-evidence','constraint','deployment-b'),('delegation-missing-evidence','delegatee','workload-b'),('delegation-missing-evidence','delegator','service-a'),('delegation-missing-evidence','lineage','lineage-workload-b'),('delegation-missing-evidence','required-audience','secret-store'),('delegation-missing-evidence','revision','revision-workload-b-1'),('delegation-missing-evidence','scope','deployment-b'),('delegation-missing-evidence','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-retracted','authority','read-secret'),('delegation-retracted','constraint','deployment-old'),('delegation-retracted','delegatee','workload-old'),('delegation-retracted','delegator','service-a'),('delegation-retracted','lineage','lineage-workload-old'),('delegation-retracted','required-audience','secret-store'),('delegation-retracted','revision','revision-workload-old-2'),('delegation-retracted','scope','deployment-old'),('delegation-retracted','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-workload','authority','read-secret'),('delegation-workload','constraint','deployment-9'),('delegation-workload','delegatee','workload-a'),('delegation-workload','delegator','service-a'),('delegation-workload','lineage','lineage-workload'),('delegation-workload','required-audience','secret-store'),('delegation-workload','revision','revision-workload-1'),('delegation-workload','scope','deployment-9'),('delegation-workload','valid-until','2026-12-31T23:59:59+09:00'),
('delegation-wrong-audience','authority','inspect-alert'),('delegation-wrong-audience','constraint','case-19'),('delegation-wrong-audience','delegatee','agent-b'),('delegation-wrong-audience','delegator','operator-a'),('delegation-wrong-audience','lineage','lineage-agent-b'),('delegation-wrong-audience','required-audience','soc-console'),('delegation-wrong-audience','revision','revision-agent-b-1'),('delegation-wrong-audience','scope','case-19'),('delegation-wrong-audience','valid-until','2026-12-31T23:59:59+09:00');

INSERT INTO delegation_observation VALUES
('delegation-accountant','2026-07-17T15:00:00+09:00','fiscal-2026','tax-authority'),
('delegation-agent','2026-07-17T15:00:00+09:00','case-17','soc-console'),
('delegation-expired','2026-07-17T15:00:00+09:00','case-old','soc-console'),
('delegation-guardian','2026-07-17T15:00:00+09:00','child-a','hospital-a'),
('delegation-missing-evidence','2026-07-17T15:00:00+09:00','deployment-b','secret-store'),
('delegation-retracted','2026-07-17T15:00:00+09:00','deployment-old','secret-store'),
('delegation-workload','2026-07-17T15:00:00+09:00','deployment-9','secret-store'),
('delegation-wrong-audience','2026-07-17T15:00:00+09:00','case-19','consumer-app');

INSERT INTO attestation VALUES
('delegation-accountant','att-accountant'),('delegation-agent','att-agent'),('delegation-expired','att-expired'),('delegation-guardian','att-guardian'),('delegation-retracted','att-retracted'),('delegation-workload','att-workload'),('delegation-wrong-audience','att-agent-b');
INSERT INTO retraction VALUES('delegation-retracted','retract-workload-old');
INSERT INTO evaluation_case VALUES('accountant-valid','delegation-accountant'),('agent-valid','delegation-agent'),('guardian-valid','delegation-guardian'),('workload-valid','delegation-workload');
