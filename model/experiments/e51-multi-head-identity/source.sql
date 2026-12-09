CREATE TABLE accepted_head(case_id TEXT, authority_id TEXT, root_id TEXT, PRIMARY KEY(case_id,root_id));
CREATE TABLE root_fact(root_id TEXT, subject_id TEXT, predicate TEXT, object_value TEXT, effect TEXT, PRIMARY KEY(root_id,subject_id,predicate,object_value,effect));
CREATE TABLE object_field(object_id TEXT,field_name TEXT,value_ref TEXT,PRIMARY KEY(object_id,field_name,value_ref));
CREATE TABLE case_definition(case_id TEXT PRIMARY KEY,definition_id TEXT);
CREATE TABLE accepted_merge(case_id TEXT PRIMARY KEY,authority_id TEXT,root_id TEXT,status TEXT,subject_id TEXT,predicate TEXT,object_value TEXT);
INSERT INTO accepted_head VALUES('grant-retract','authority-a','r-grant'),('grant-retract','authority-a','r-retract'),('private-role','authority-a','r-private'),('private-role','authority-a','r-role');
INSERT INTO root_fact VALUES
('r-grant','agent-a','delegated-authority','inspect-alert','grant'),
('r-private','person-a','recovery-secret','recovery-secret-a','present'),
('r-retract','agent-a','delegated-authority','inspect-alert','retract'),
('r-role','person-a','operator-role','soc-analyst','present');
INSERT INTO object_field VALUES
('profile-public-ops','include-predicate','operator-role'),
('profile-require-single-head','require-head-count','1');
INSERT INTO case_definition VALUES('grant-retract','profile-require-single-head'),('private-role','profile-public-ops');
INSERT INTO accepted_merge VALUES('after-merge','authority-a','r-merge','complete','agent-a','delegated-authority','none');
