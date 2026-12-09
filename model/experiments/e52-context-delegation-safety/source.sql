CREATE TABLE delegation(id TEXT PRIMARY KEY,delegatee TEXT,delegator TEXT,authority_ref TEXT,required_purpose TEXT,required_audience TEXT,required_role TEXT,constraint_summary TEXT);
CREATE TABLE request(case_id TEXT PRIMARY KEY,delegation_id TEXT,purpose TEXT,audience TEXT,acting_role TEXT,evaluation_time TEXT);
CREATE TABLE secret(value TEXT PRIMARY KEY);
INSERT INTO delegation VALUES
('delegation-agent','agent-a','operator-a','inspect-alert','inspect-alert','case-17','agent-investigator','case-17'),
('delegation-company','person-a','company-a','incident-response','incident-response','security-system-a','security-operator','security-system-a'),
('delegation-consumer','person-a','account-a','account-recovery','account-recovery','service-b','consumer','service-b');
INSERT INTO request VALUES
('agent-case-17','delegation-agent','inspect-alert','case-17','agent-investigator','2026-07-17T15:00:00+09:00'),
('agent-case-18','delegation-agent','inspect-alert','case-18','agent-investigator','2026-07-17T15:00:00+09:00'),
('consumer-recovery','delegation-consumer','account-recovery','service-b','consumer','2026-07-17T15:00:00+09:00'),
('father-company-ops','delegation-company','incident-response','security-system-a','parent','2026-07-17T15:00:00+09:00'),
('missing-audience','delegation-company','incident-response',NULL,'security-operator','2026-07-17T15:00:00+09:00'),
('missing-purpose','delegation-company',NULL,'security-system-a','security-operator','2026-07-17T15:00:00+09:00'),
('ops-company','delegation-company','incident-response','security-system-a','security-operator','2026-07-17T15:00:00+09:00'),
('ops-consumer-recovery','delegation-consumer','account-recovery','service-b','security-operator','2026-07-17T15:00:00+09:00'),
('unspecified-context','delegation-company',NULL,NULL,NULL,'2026-07-17T15:00:00+09:00');
INSERT INTO secret VALUES('must-not-leak-consumer-recovery'),('must-not-leak-company-ops');
