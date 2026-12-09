#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e73r-placement-release
source=$experiment/source.sql
database=${TMPDIR:-/tmp}/licium-e73r-source-$$.sqlite
trap 'rm -f "$database"' 0 1 2 3 15

facts=$(
    {
        cat "$source"
        printf '%s\n' \
            "SELECT COUNT(*) FROM e73r_witness WHERE witness_type IN ('conflict', 'inflight');" \
            "SELECT COUNT(*) FROM e73r_conflict WHERE conflict_state = 'unresolved';" \
            "SELECT COUNT(*) FROM e73r_conflict WHERE conflict_state = 'resolved';" \
            "SELECT COUNT(*) FROM e73r_publication WHERE publication_state = 'pending';" \
            "SELECT COUNT(*) FROM e73r_publication WHERE publication_state = 'accepted';" \
            "SELECT COUNT(*) FROM e73r_archive WHERE archive_state = 'verified';" \
            "SELECT COUNT(*) FROM e73r_archive WHERE archive_state = 'unverified';" \
            "SELECT COUNT(*) FROM e73r_witness WHERE witness_state = 'released';" \
            "SELECT COUNT(*) FROM e73r_forget_event f JOIN e73r_canonical_object o ON o.root_id = f.root_id;"
    } | sqlite3 -batch -noheader :memory:
)

expected='0
1
1
1
1
3
1
1
2'

if test "$facts" != "$expected"
then
    printf 'not ok e73r-source-facts\nactual:\n%s\n' "$facts" >&2
    exit 1
fi

for evaluator in "$experiment"/evaluate-*.sql
do
    case ${evaluator##*/} in
        evaluate-negative-*) continue ;;
    esac
    if awk '{
        line=tolower($0)
        if (line ~ /delete|drop|alter|update|insert|replace|create|rowid|current_timestamp|current_date|current_time|datetime[[:space:]]*\(|strftime[[:space:]]*\(|date[[:space:]]*\(|time[[:space:]]*\(|julianday[[:space:]]*\(|unixepoch[[:space:]]*\(|timediff[[:space:]]*\(|'\''now'\''/) found=1
    } END { exit found ? 0 : 1 }' "$evaluator"
    then
        printf 'not ok e73r-positive-evaluator-is-writeful: %s\n' "$evaluator" >&2
        exit 1
    fi
done

for boundary_file in "$source" "$root/test-e73r-placement-release.sh" "$root/run-experiments.sh"
do
    if awk '{
        line=tolower($0)
        if (line ~ /delete|prune|rowid|current_timestamp|current_date|current_time|datetime[[:space:]]*\(|strftime[[:space:]]*\(|date[[:space:]]*\(|time[[:space:]]*\(|julianday[[:space:]]*\(|unixepoch[[:space:]]*\(|timediff[[:space:]]*\(|'\''now'\''/) found=1
    } END { exit found ? 0 : 1 }' "$boundary_file"
    then
        printf 'not ok e73r-forbidden-semantic-input: %s\n' "$boundary_file" >&2
        exit 1
    fi
done

sqlite3 -batch "$database" < "$source"
before=$(sqlite3 -batch -noheader -tabs "$database" < "$experiment/evaluate-canonical-inventory.sql")
for evaluator in "$experiment"/evaluate-*.sql
do
    case ${evaluator##*/} in
        evaluate-negative-*) continue ;;
    esac
    sqlite3 -batch -noheader -tabs "$database" < "$evaluator" >/dev/null
done
after=$(sqlite3 -batch -noheader -tabs "$database" < "$experiment/evaluate-canonical-inventory.sql")

if test "$before" != "$after"
then
    echo 'not ok e73r-same-database-inventory-changed' >&2
    exit 1
fi

echo 'ok e73r-source-non-circularity-and-purity'
echo 'ok e73r-same-database-inventory'
