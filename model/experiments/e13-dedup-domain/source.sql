CREATE TABLE e13_store (domain_kind TEXT, tenant_label TEXT, secret_bytes TEXT, object_label TEXT);

INSERT INTO e13_store VALUES
    ('global', 'tenant-a', 'SECRET-XYZ', 'object-global'),
    ('global', 'tenant-b', 'SECRET-XYZ', 'object-global'),
    ('scoped', 'tenant-a', 'SECRET-XYZ', 'object-a'),
    ('scoped', 'tenant-b', 'SECRET-XYZ', 'object-b');
