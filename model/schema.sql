-- Deliberately smaller than a product schema.
-- SQLite rowid is physical and MUST NOT be used as Licium entry identity.
CREATE TABLE pairs (
    id    TEXT NOT NULL,
    value TEXT NOT NULL
);

