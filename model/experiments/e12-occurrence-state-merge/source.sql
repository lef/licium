CREATE TABLE e12_state (case_label TEXT, id TEXT, value TEXT, occ_tag TEXT, tag_status TEXT);
CREATE TABLE e12_ops (op_id TEXT);

INSERT INTO e12_state VALUES
    ('case-a', 'x', 'y', 'occ-a', 'active'),
    ('case-a', 'x', 'y', 'occ-b', 'active'),
    ('case-b', 'x', 'y', 'occ-s', 'active'),
    ('case-b', 'x', 'y', 'occ-s', 'active'),
    ('case-c', 'x', 'y', 'occ-a', 'active'),
    ('case-c', 'x', 'y', 'occ-b', 'tombstoned');
