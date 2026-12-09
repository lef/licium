CREATE TABLE context_import (
    context_id          TEXT NOT NULL,
    selector_id         TEXT NOT NULL,
    selector_revision_id TEXT NOT NULL,
    anchor              TEXT NOT NULL,
    required_relation   TEXT NOT NULL,
    selector_source     TEXT NOT NULL,
    requirement         TEXT NOT NULL
);

CREATE TABLE context_definition (
    context_id          TEXT NOT NULL,
    selector_id         TEXT NOT NULL,
    selector_revision_id TEXT NOT NULL,
    anchor              TEXT NOT NULL,
    required_relation   TEXT NOT NULL,
    selector_source     TEXT NOT NULL,
    requirement         TEXT NOT NULL
);
