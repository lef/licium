CREATE TABLE pair (
    subject_id TEXT NOT NULL,
    value_kind TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (subject_id, value_kind, value)
);

CREATE TABLE relation (
    relation_id TEXT PRIMARY KEY,
    subject_id TEXT NOT NULL,
    predicate TEXT NOT NULL,
    object_id TEXT NOT NULL
);

CREATE TABLE object_field (
    object_id TEXT NOT NULL,
    field_name TEXT NOT NULL,
    value_ref TEXT NOT NULL,
    PRIMARY KEY (object_id, field_name, value_ref)
);

CREATE TABLE root_member (
    root_id TEXT NOT NULL,
    member_kind TEXT NOT NULL,
    member_ref TEXT NOT NULL,
    PRIMARY KEY (root_id, member_kind, member_ref)
);

CREATE TABLE evaluation_case (
    case_id TEXT PRIMARY KEY,
    root_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    definition_object_id TEXT NOT NULL,
    definition_candidate TEXT NOT NULL
);

CREATE TABLE definition_request (
    case_id TEXT PRIMARY KEY,
    requested_definition TEXT NOT NULL,
    resolution_mode TEXT NOT NULL,
    observation_id TEXT NOT NULL
);

CREATE TABLE active_definition (
    observation_id TEXT NOT NULL,
    definition_lineage_id TEXT NOT NULL,
    definition_object_id TEXT NOT NULL,
    PRIMARY KEY (observation_id, definition_lineage_id)
);

CREATE TABLE definition_result (
    definition_object_id TEXT PRIMARY KEY,
    result_id TEXT NOT NULL
);

INSERT INTO pair VALUES
    ('agent-session-a', 'agent-secret', 'must-not-leak-agent-secret'),
    ('agent-session-a', 'invocation-purpose', 'inspect-alert'),
    ('agent-session-a', 'runtime-key', 'key-agent-a'),
    ('person-a', 'department', 'engineering'),
    ('person-a', 'display-name', 'alice'),
    ('person-a', 'employee-number', 'emp-001'),
    ('person-a', 'public-key', 'key-person-a'),
    ('person-a', 'recovery-secret', 'must-not-leak-recovery-secret');

INSERT INTO relation VALUES
    ('rel-agent-deployment', 'agent-session-a', 'deployment', 'deployment-a'),
    ('rel-agent-tool', 'agent-session-a', 'delegated-tool', 'tool-inspect'),
    ('rel-deployment-service', 'deployment-a', 'service', 'service-a'),
    ('rel-person-company', 'person-a', 'employee-of', 'company-a'),
    ('rel-person-family', 'person-a', 'parent-of', 'child-a'),
    ('rel-service-org', 'service-a', 'member-of', 'organization-a');

INSERT INTO object_field VALUES
    ('def-human-d1', 'include-value-kind', 'display-name'),
    ('def-human-d2', 'include-predicate', 'employee-of'),
    ('def-human-d3', 'require-value-kind', 'public-key'),
    ('def-human-d4', 'include-predicate', 'employee-of'),
    ('def-human-d4', 'include-value-kind', 'department'),
    ('def-human-d4', 'include-value-kind', 'employee-number'),
    ('def-nhi-d2', 'include-predicate', 'service'),
    ('def-nhi-d3', 'include-predicate-depth', 'deployment:1'),
    ('def-nhi-d3', 'include-predicate-depth', 'member-of:3'),
    ('def-nhi-d3', 'include-predicate-depth', 'service:2'),
    ('def-nhi-d3', 'include-value-kind', 'runtime-key'),
    ('def-nhi-d4', 'include-predicate', 'delegated-tool'),
    ('def-nhi-d4', 'include-value-kind', 'invocation-purpose'),
    ('def-employment-r1', 'include-value-kind', 'employee-number'),
    ('def-employment-r2', 'include-value-kind', 'department');

INSERT INTO root_member VALUES
    ('root-human-d1', 'pair', 'person-a:display-name:alice'),
    ('root-human-d2', 'relation', 'rel-person-company'),
    ('root-human-d3', 'pair', 'person-a:display-name:alice'),
    ('root-human-d4', 'pair', 'person-a:department:engineering'),
    ('root-human-d4', 'pair', 'person-a:employee-number:emp-001'),
    ('root-human-d4', 'relation', 'rel-person-company'),
    ('root-nhi-d2', 'relation', 'rel-agent-deployment'),
    ('root-nhi-d3', 'pair', 'agent-session-a:runtime-key:key-agent-a'),
    ('root-nhi-d3', 'relation', 'rel-agent-deployment'),
    ('root-nhi-d3', 'relation', 'rel-deployment-service'),
    ('root-nhi-d3', 'relation', 'rel-service-org'),
    ('root-nhi-d4', 'pair', 'agent-session-a:invocation-purpose:inspect-alert'),
    ('root-nhi-d4', 'relation', 'rel-agent-tool');

INSERT INTO evaluation_case VALUES
    ('human-d1', 'root-human-d1', 'person-a', 'def-human-d1', 'd1-values-only'),
    ('human-d2', 'root-human-d2', 'person-a', 'def-human-d2', 'd2-values-relations'),
    ('human-d3', 'root-human-d3', 'person-a', 'def-human-d3', 'd3-bounded-traversal'),
    ('human-d4', 'root-human-d4', 'person-a', 'def-human-d4', 'd4-constrained-complete'),
    ('nhi-d2', 'root-nhi-d2', 'agent-session-a', 'def-nhi-d2', 'd2-values-relations'),
    ('nhi-d3', 'root-nhi-d3', 'agent-session-a', 'def-nhi-d3', 'd3-bounded-traversal'),
    ('nhi-d4', 'root-nhi-d4', 'agent-session-a', 'def-nhi-d4', 'd4-constrained-complete');

INSERT INTO definition_request VALUES
    ('historical-explicit', 'def-employment-r1', 'explicit', 'observation-later'),
    ('historical-latest', 'def-employment-r1', 'active-lineage', 'observation-later');

INSERT INTO active_definition VALUES
    ('observation-later', 'def-employment', 'def-employment-r2');

INSERT INTO definition_result VALUES
    ('def-employment-r1', 'result-employment-r1'),
    ('def-employment-r2', 'result-employment-r2');
