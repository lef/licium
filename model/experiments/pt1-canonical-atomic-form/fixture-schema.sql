CREATE TABLE logical_import (
    fixture_id           TEXT NOT NULL,
    fixture_group        TEXT NOT NULL,
    record_kind          TEXT NOT NULL,
    subject              TEXT NOT NULL,
    attribute_or_relation TEXT NOT NULL,
    object_or_literal    TEXT NOT NULL,
    value_type           TEXT NOT NULL,
    source               TEXT NOT NULL,
    operation            TEXT NOT NULL,
    effective_interval   TEXT NOT NULL
);

CREATE TABLE logical_record (
    fixture_id           TEXT NOT NULL,
    fixture_group        TEXT NOT NULL,
    record_kind          TEXT NOT NULL,
    subject              TEXT NOT NULL,
    attribute_or_relation TEXT NOT NULL,
    object_or_literal    TEXT NOT NULL,
    value_type           TEXT NOT NULL,
    source               TEXT NOT NULL,
    operation            TEXT NOT NULL,
    effective_interval   TEXT NOT NULL
);
