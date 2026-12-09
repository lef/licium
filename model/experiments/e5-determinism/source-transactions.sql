BEGIN;
INSERT INTO pairs (id, value) VALUES
    ('workload/run-42', 'deployment/d1'),
    ('workload/run-42', 'sentinel:unselected'),
    ('deployment/d1', 'service/s1');
COMMIT;

BEGIN;
INSERT INTO pairs (id, value) VALUES
    ('service/s1', 'service-name:billing'),
    ('service/s1', 'service-name:billing'),
    ('service/s1', 'organization/missing');
COMMIT;

CREATE TABLE selection_profile (id TEXT NOT NULL, value TEXT NOT NULL, selected INTEGER NOT NULL);
INSERT INTO selection_profile (id, value, selected) VALUES
    ('workload/run-42', 'deployment/d1', 1),
    ('workload/run-42', 'sentinel:unselected', 0),
    ('deployment/d1', 'service/s1', 1),
    ('service/s1', 'service-name:billing', 1),
    ('service/s1', 'organization/missing', 1);

CREATE TABLE provenance (id TEXT NOT NULL, value TEXT NOT NULL, source_ref TEXT NOT NULL);
INSERT INTO provenance (id, value, source_ref) VALUES
    ('workload/run-42', 'deployment/d1', 'source:runtime'),
    ('deployment/d1', 'service/s1', 'source:control-plane'),
    ('service/s1', 'service-name:billing', 'source:catalog'),
    ('service/s1', 'organization/missing', 'source:organization-map');

CREATE TABLE reference_profile (id TEXT NOT NULL, value TEXT NOT NULL, kind TEXT NOT NULL);
INSERT INTO reference_profile (id, value, kind) VALUES
    ('workload/run-42', 'deployment/d1', 'ref'),
    ('deployment/d1', 'service/s1', 'ref'),
    ('service/s1', 'service-name:billing', 'literal'),
    ('service/s1', 'organization/missing', 'ref');

