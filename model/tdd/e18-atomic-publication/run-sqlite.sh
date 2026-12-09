#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

tmp=${TMPDIR:-/tmp}/licium-e18-run-$$
db=$tmp/state.db
commands=$tmp/writer-commands
staged=$tmp/writer-staged
committed=$tmp/writer-committed
writer_pid=
commands_open=false

cleanup()
{
    if test -n "$writer_pid"
    then
        kill "$writer_pid" 2>/dev/null || true
    fi
    if test "$commands_open" = true
    then
        exec 3>&-
    fi
    rm -f "$db" "$db-shm" "$db-wal" "$commands" "$staged" "$committed"
    rmdir "$tmp" 2>/dev/null || true
}
trap cleanup 0 1 2 3 15

mkdir "$tmp"
mkfifo "$commands" "$staged" "$committed"

sqlite3 -batch "$db" >/dev/null <<'SQL'
PRAGMA journal_mode = WAL;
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
SQL

(
    sqlite3 -batch -noheader -tabs "$db" < "$commands" |
        while IFS= read -r line
        do
            case $line in
                __E18_STAGED__)
                    printf '%s\n' 'staged' > "$staged"
                    ;;
                __E18_COMMITTED__)
                    printf '%s\n' 'committed' > "$committed"
                    ;;
                *)
                    printf '%s\n' "$line" >&2
                    ;;
            esac
        done
) &
writer_pid=$!

exec 3> "$commands"
commands_open=true
printf '%s\n' '.bail on' >&3
printf '%s\n' 'BEGIN IMMEDIATE;' >&3
printf '%s\n' "INSERT INTO state_component VALUES ('r1', 'association', 'new-value');" >&3
printf '%s\n' '.print __E18_STAGED__' >&3

IFS= read -r signal < "$staged"
test "$signal" = 'staged'

sqlite3 -batch -noheader -tabs "$db" <<'SQL'
SELECT 'during-build', current_root.root_handle,
       state_component.component, state_component.value
FROM current_root
JOIN state_component USING (root_handle)
ORDER BY state_component.component;
SQL

printf '%s\n' "INSERT INTO state_component VALUES ('r1', 'relation', 'new-target');" >&3
printf '%s\n' "UPDATE current_root SET root_handle = 'r1';" >&3
printf '%s\n' 'COMMIT;' >&3
printf '%s\n' '.print __E18_COMMITTED__' >&3
printf '%s\n' '.quit' >&3

IFS= read -r signal < "$committed"
test "$signal" = 'committed'
exec 3>&-
commands_open=false
wait "$writer_pid"
writer_pid=

sqlite3 -batch -noheader -tabs "$db" <<'SQL'
SELECT 'after-publish', current_root.root_handle,
       state_component.component, state_component.value
FROM current_root
JOIN state_component USING (root_handle)
ORDER BY state_component.component;
SQL
