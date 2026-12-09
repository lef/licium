#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

sqlite3 -batch -noheader -tabs :memory: <<'SQL'
CREATE TABLE state_component (
    root_handle TEXT NOT NULL,
    component TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root_handle, component)
);
CREATE TABLE current_root (root_handle TEXT NOT NULL);
INSERT INTO state_component VALUES ('r0', 'association', 'old-value');
INSERT INTO state_component VALUES ('r0', 'relation', 'old-target');
INSERT INTO current_root VALUES ('r0');

BEGIN IMMEDIATE;
INSERT INTO state_component VALUES ('r1', 'association', 'new-value');
UPDATE current_root SET root_handle = 'r1';
COMMIT;

SELECT 'after-publish', current_root.root_handle,
       state_component.component, state_component.value
FROM current_root
JOIN state_component USING (root_handle)
ORDER BY state_component.component;
SQL
