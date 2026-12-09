CREATE TABLE e14_rotation (logical_label TEXT, storage_label TEXT, version TEXT);
CREATE TABLE e14_present (storage_label TEXT, present TEXT);
CREATE TABLE e14_logical_map (logical_label TEXT, current_storage_label TEXT);
CREATE TABLE e14_pin (storage_label TEXT, pinned TEXT);

INSERT INTO e14_rotation VALUES
    ('logical-a', 'storage-v1', 'v1'), ('logical-a', 'storage-v2', 'v2');
INSERT INTO e14_present VALUES
    ('storage-v1', 'absent'), ('storage-v2', 'present');
INSERT INTO e14_logical_map VALUES ('logical-a', 'storage-v2');
INSERT INTO e14_pin VALUES ('storage-v1', 'no'), ('storage-v2', 'yes');
