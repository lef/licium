CREATE TABLE e11_object (object_label TEXT, kind TEXT);
CREATE TABLE e11_assoc_state (object_label TEXT, id TEXT, value TEXT);
CREATE TABLE e11_prov (prov_kind TEXT, locus TEXT);
CREATE TABLE e11_ops (op_id TEXT);
CREATE TABLE e11_requested_history (item_kind TEXT, item_label TEXT);
CREATE TABLE e11_byte_pin (case_label TEXT, exact_object_pinned TEXT, encoding_pinned TEXT);

INSERT INTO e11_object VALUES
    ('content-a1', 'content'), ('content-a2', 'content'), ('bundle-a2', 'bundle');
INSERT INTO e11_assoc_state VALUES
    ('content-a1', 'x', 'y1'), ('content-a2', 'x', 'y2');
INSERT INTO e11_prov VALUES
    ('assoc-source', 'association'),
    ('operation-actor', 'operation'),
    ('operation-time', 'operation');
INSERT INTO e11_requested_history VALUES
    ('transition', 'transition-order'), ('unpinned-root', 'r2');
INSERT INTO e11_byte_pin VALUES
    ('byte-pinned', 'yes', 'yes'), ('byte-unpinned', 'no', 'yes');
