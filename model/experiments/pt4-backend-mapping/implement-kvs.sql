CREATE TABLE generic_kv (
    model       TEXT NOT NULL,
    object_key  TEXT NOT NULL,
    object_bytes TEXT NOT NULL,
    PRIMARY KEY (model, object_key)
) WITHOUT ROWID;

CREATE TABLE generic_ref (
    model       TEXT NOT NULL,
    ref_name    TEXT NOT NULL,
    current_key TEXT NOT NULL,
    PRIMARY KEY (model, ref_name)
) WITHOUT ROWID;

CREATE TABLE pt4_kvs_result (
    model       TEXT NOT NULL,
    case_id     TEXT NOT NULL,
    result_kind TEXT NOT NULL,
    detail      TEXT NOT NULL,
    PRIMARY KEY (model, case_id)
) WITHOUT ROWID;

INSERT INTO generic_kv (model, object_key, object_bytes)
SELECT model, 'obj/a', 'bytes-a'
FROM kvs_model_order
ORDER BY insertion_order;

INSERT INTO pt4_kvs_result
SELECT model, 'put-new', 'inserted', object_bytes
FROM generic_kv
WHERE object_key = 'obj/a';

INSERT INTO pt4_kvs_result
SELECT
    model,
    'put-replay',
    CASE WHEN object_bytes = 'bytes-a' THEN 'existing-same' ELSE 'collision' END,
    object_bytes
FROM generic_kv
WHERE object_key = 'obj/a';

INSERT INTO pt4_kvs_result
SELECT
    model,
    'put-collision',
    CASE WHEN object_bytes = 'bytes-b' THEN 'existing-same' ELSE 'collision' END,
    object_bytes
FROM generic_kv
WHERE object_key = 'obj/a';

INSERT INTO pt4_kvs_result
SELECT model, 'get-existing', 'found', object_bytes
FROM generic_kv
WHERE object_key = 'obj/a';

INSERT INTO pt4_kvs_result
SELECT model, 'get-missing', 'missing', '-'
FROM kvs_model_order
WHERE NOT EXISTS (
    SELECT 1 FROM generic_kv
    WHERE generic_kv.model = kvs_model_order.model
      AND object_key = 'obj/missing'
);

INSERT INTO generic_kv (model, object_key, object_bytes)
SELECT model, 'obj/b', 'bytes-b'
FROM kvs_model_order
ORDER BY insertion_order;

INSERT INTO pt4_kvs_result
SELECT model, 'scan-prefix', 'found', CAST(count(*) AS TEXT)
FROM generic_kv
WHERE object_key >= 'obj/' AND object_key < 'obj0'
GROUP BY model;

INSERT INTO generic_ref (model, ref_name, current_key)
SELECT model, 'current', 'R0'
FROM kvs_model_order
ORDER BY insertion_order;

UPDATE generic_ref
SET current_key = 'R1'
WHERE ref_name = 'current'
  AND current_key = 'R0';

INSERT INTO pt4_kvs_result
SELECT model, 'cas-publish', 'published', current_key
FROM generic_ref
WHERE ref_name = 'current';

INSERT INTO pt4_kvs_result
SELECT
    model,
    'cas-stale',
    CASE WHEN current_key = 'R0' THEN 'published' ELSE 'stale-current' END,
    current_key
FROM generic_ref
WHERE ref_name = 'current';

INSERT INTO pt4_kvs_result
SELECT
    model,
    'cas-retry',
    CASE WHEN current_key = 'R1' THEN 'already-current' ELSE 'stale-current' END,
    current_key
FROM generic_ref
WHERE ref_name = 'current';
