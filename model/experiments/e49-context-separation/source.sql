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
CREATE TABLE evaluation_case (
    case_id TEXT PRIMARY KEY,
    subject_id TEXT NOT NULL,
    definition_object_id TEXT NOT NULL,
    tenant_id TEXT NOT NULL,
    authority_domain TEXT NOT NULL
);
CREATE TABLE context_binding (
    case_id TEXT NOT NULL,
    binding_kind TEXT NOT NULL,
    binding_value TEXT NOT NULL,
    PRIMARY KEY (case_id, binding_kind)
);

INSERT INTO pair VALUES
    ('person-a', 'company-private-key', 'must-not-leak-company-private-key'),
    ('person-a', 'department', 'engineering'),
    ('person-a', 'display-name', 'alice'),
    ('person-a', 'email', 'alice@example.test'),
    ('person-a', 'employee-number', 'emp-001'),
    ('person-a', 'family-private-note', 'must-not-leak-family-private-note'),
    ('person-a', 'operator-role', 'soc-analyst'),
    ('person-a', 'recovery-secret', 'must-not-leak-recovery-secret');

INSERT INTO relation VALUES
    ('rel-account', 'person-a', 'account-at', 'service-b'),
    ('rel-employee', 'person-a', 'employee-of', 'company-a'),
    ('rel-ops', 'person-a', 'operates', 'security-system-a'),
    ('rel-parent', 'person-a', 'parent-of', 'child-a');

INSERT INTO object_field VALUES
    ('def-consumer', 'include-predicate', 'account-at'),
    ('def-consumer', 'include-value-kind', 'email'),
    ('def-consumer', 'require-audience', 'service-b'),
    ('def-consumer', 'require-purpose', 'account-login'),
    ('def-consumer', 'require-relationship', 'customer'),
    ('def-employment', 'include-predicate', 'employee-of'),
    ('def-employment', 'include-value-kind', 'department'),
    ('def-employment', 'include-value-kind', 'employee-number'),
    ('def-employment', 'require-acting-role', 'employee'),
    ('def-employment', 'require-audience', 'company-a'),
    ('def-employment', 'require-purpose', 'employment-proof'),
    ('def-father', 'include-predicate', 'parent-of'),
    ('def-father', 'include-value-kind', 'display-name'),
    ('def-father', 'require-audience', 'child-a'),
    ('def-father', 'require-purpose', 'family-care'),
    ('def-father', 'require-relationship', 'parent'),
    ('def-ops', 'include-predicate', 'operates'),
    ('def-ops', 'include-value-kind', 'operator-role'),
    ('def-ops', 'require-acting-role', 'security-operator'),
    ('def-ops', 'require-audience', 'security-system-a'),
    ('def-ops', 'require-purpose', 'incident-response');

INSERT INTO evaluation_case VALUES
    ('consumer', 'person-a', 'def-consumer', 'tenant-shared', 'authority-shared'),
    ('employment', 'person-a', 'def-employment', 'tenant-shared', 'authority-shared'),
    ('father', 'person-a', 'def-father', 'tenant-shared', 'authority-shared'),
    ('missing-audience', 'person-a', 'def-ops', 'tenant-shared', 'authority-shared'),
    ('ops', 'person-a', 'def-ops', 'tenant-shared', 'authority-shared'),
    ('ops-wrong-audience', 'person-a', 'def-ops', 'tenant-shared', 'authority-shared');

INSERT INTO context_binding VALUES
    ('consumer', 'audience', 'service-b'),
    ('consumer', 'purpose', 'account-login'),
    ('consumer', 'relationship', 'customer'),
    ('employment', 'acting-role', 'employee'),
    ('employment', 'audience', 'company-a'),
    ('employment', 'purpose', 'employment-proof'),
    ('father', 'audience', 'child-a'),
    ('father', 'purpose', 'family-care'),
    ('father', 'relationship', 'parent'),
    ('missing-audience', 'acting-role', 'security-operator'),
    ('missing-audience', 'purpose', 'incident-response'),
    ('ops', 'acting-role', 'security-operator'),
    ('ops', 'audience', 'security-system-a'),
    ('ops', 'purpose', 'incident-response'),
    ('ops-wrong-audience', 'acting-role', 'security-operator'),
    ('ops-wrong-audience', 'audience', 'service-b'),
    ('ops-wrong-audience', 'purpose', 'incident-response');
