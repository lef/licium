CREATE TABLE e10_assoc (
    case_id TEXT NOT NULL,
    id_label TEXT NOT NULL,
    src_label TEXT NOT NULL,
    occ_label TEXT NOT NULL,
    value_bytes TEXT NOT NULL,
    ctx TEXT NOT NULL
);

INSERT INTO e10_assoc VALUES
    ('case-a', 'id-a', 'src-1', 'occ-1', 'shared-bytes', 'ctx-ref'),
    ('case-b', 'id-b', 'src-1', 'occ-1', 'shared-bytes', 'ctx-ref'),
    ('case-c', 'id-a', 'src-1', 'occ-2', 'shared-bytes', 'ctx-ref'),
    ('case-d', 'id-a', 'src-2', 'occ-1', 'shared-bytes', 'ctx-lit');
