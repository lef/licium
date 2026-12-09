#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

tmp=${TMPDIR:-/tmp}/licium-e16-run-$$
db=$tmp/state.db
commands=$tmp/reader-commands
ready=$tmp/reader-ready
reader_output=$tmp/reader.tsv
reader_pid=
commands_open=false

cleanup()
{
    if test -n "$reader_pid"
    then
        kill "$reader_pid" 2>/dev/null || true
    fi
    if test "$commands_open" = true
    then
        exec 3>&-
    fi
    rm -f "$db" "$db-shm" "$db-wal" "$commands" "$ready" "$reader_output"
    rmdir "$tmp" 2>/dev/null || true
}
trap cleanup 0 1 2 3 15

mkdir "$tmp"
mkfifo "$commands" "$ready"

sqlite3 -batch "$db" >/dev/null <<'SQL'
PRAGMA journal_mode = WAL;
CREATE TABLE state_value (
    root TEXT NOT NULL,
    id TEXT NOT NULL,
    value TEXT NOT NULL,
    PRIMARY KEY (root, id, value)
);
CREATE TABLE current_root (root TEXT NOT NULL);
INSERT INTO state_value VALUES ('r0', 'x', 'old');
INSERT INTO current_root VALUES ('r0');
SQL

(
    sqlite3 -batch -noheader -tabs "$db" < "$commands" |
        while IFS= read -r line
        do
            if test "$line" = '__E16_READER_READY__'
            then
                printf '%s\n' 'ready' > "$ready"
            else
                printf '%s\n' "$line"
            fi
        done > "$reader_output"
) &
reader_pid=$!

exec 3> "$commands"
commands_open=true
printf '%s\n' 'BEGIN;' >&3
printf '%s\n' "SELECT 'reader-before', current_root.root, state_value.id, state_value.value" >&3
printf '%s\n' 'FROM current_root JOIN state_value USING (root)' >&3
printf '%s\n' 'ORDER BY state_value.id, state_value.value;' >&3
printf '%s\n' '.print __E16_READER_READY__' >&3

IFS= read -r signal < "$ready"
test "$signal" = 'ready'

sqlite3 -batch "$db" >/dev/null <<'SQL'
BEGIN IMMEDIATE;
INSERT INTO state_value VALUES ('r1', 'x', 'new');
UPDATE current_root SET root = 'r1';
COMMIT;
SQL

printf '%s\n' "SELECT 'reader-after', current_root.root, state_value.id, state_value.value" >&3
printf '%s\n' 'FROM current_root JOIN state_value USING (root)' >&3
printf '%s\n' 'ORDER BY state_value.id, state_value.value;' >&3
printf '%s\n' 'COMMIT;' >&3
printf '%s\n' '.quit' >&3
exec 3>&-
commands_open=false
wait "$reader_pid"
reader_pid=

cat "$reader_output"
sqlite3 -batch -noheader -tabs "$db" <<'SQL'
SELECT 'new-reader', current_root.root, state_value.id, state_value.value
FROM current_root JOIN state_value USING (root)
ORDER BY state_value.id, state_value.value;
SQL
