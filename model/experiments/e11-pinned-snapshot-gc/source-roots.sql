CREATE TABLE e11_reach_assoc (root_label TEXT, assoc_label TEXT, is_ref INTEGER);
CREATE TABLE e11_object_of (assoc_label TEXT, object_kind TEXT, object_label TEXT);
CREATE TABLE e11_declared_object (root_label TEXT, object_label TEXT);

INSERT INTO e11_reach_assoc VALUES
    ('root-a', 'a1', 0), ('root-a', 'a2', 1),
    ('root-b', 'a1', 0), ('root-b', 'a2', 1);
INSERT INTO e11_object_of VALUES
    ('a1', 'content', 'content-a1'),
    ('a2', 'content', 'content-a2'),
    ('a2', 'bundle', 'bundle-a2');
INSERT INTO e11_declared_object VALUES
    ('root-a', 'content-a1'), ('root-a', 'content-a2'), ('root-a', 'bundle-a2'),
    ('root-b', 'content-a1'), ('root-b', 'content-a2');
