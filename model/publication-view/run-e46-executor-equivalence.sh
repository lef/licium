#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e46-executor-equivalence
comparison_evaluator=${E46_COMPARISON_EVALUATOR:-$experiment/evaluate-final-comparison.sql}
comparison_label=${E46_COMPARISON_LABEL:-e46-final-comparison}
tmp=${TMPDIR:-/tmp}/licium-e46-$$
local_db=$tmp/local.sqlite
peer_a=$tmp/peer-a.sqlite
peer_b=$tmp/peer-b.sqlite
trap 'rm -rf "$tmp"' 0 1 2 3 15
mkdir "$tmp"

for db in "$local_db" "$peer_a" "$peer_b"
do
    cat "$experiment/schema.sql" "$experiment/source-base.sql" | sqlite3 -batch "$db"
done

test "$local_db" != "$peer_a"
test "$peer_a" != "$peer_b"

cat "$experiment/apply-local-branches.sql" | sqlite3 -batch "$local_db"
sqlite3 -batch "$local_db" <<'SQL'
INSERT INTO snapshot_head
SELECT 'local', 'concurrent', authority_domain, trust_revision, root FROM derived_head;
INSERT INTO evaluation_input VALUES
    ('local', 'concurrent', 'trust-v1', 'profile-require-single-head-v1');
INSERT INTO transition_log VALUES ('local', 4, 'derive-headset', '-', 'concurrent-heads');
SQL
cat "$experiment/apply-merge.sql" | sqlite3 -batch "$local_db"
sqlite3 -batch "$local_db" <<'SQL'
INSERT INTO transition_log VALUES
    ('local', 5, 'apply-root-publication-attestation', 'e46-r3', 'accepted');
INSERT INTO snapshot_head
SELECT 'local', 'final', authority_domain, trust_revision, root FROM derived_head;
INSERT INTO evaluation_input VALUES
    ('local', 'final', 'trust-v1', 'profile-require-single-head-v1');
INSERT INTO transition_log VALUES ('local', 6, 'derive-headset', '-', 'e46-r3');
SQL

cat "$experiment/apply-peer-a-branch.sql" | sqlite3 -batch "$peer_a"
cat "$experiment/apply-peer-b-branch.sql" | sqlite3 -batch "$peer_b"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',1,'peer-a-complete','e46-r1','local-only');"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',2,'peer-b-complete','e46-r2','local-only');"

sqlite3 -batch -noheader "$peer_a" < "$experiment/export-r1.sql" > "$tmp/r1.sql"
sqlite3 -batch "$peer_b" < "$tmp/r1.sql"
sqlite3 -batch -noheader "$peer_b" < "$experiment/export-r2.sql" > "$tmp/r2.sql"
sqlite3 -batch "$peer_a" < "$tmp/r2.sql"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',3,'exchange-branches','-','synchronized');"

cat "$experiment/apply-untrusted.sql" | sqlite3 -batch "$peer_a"
sqlite3 -batch -noheader "$peer_a" < "$experiment/export-rx.sql" > "$tmp/rx.sql"
sqlite3 -batch "$peer_b" < "$tmp/rx.sql"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',4,'store-untrusted-root-publication','e46-rx','unaccepted');"

sqlite3 -batch "$peer_a" <<'SQL'
INSERT INTO snapshot_head
SELECT 'peer', 'concurrent', authority_domain, trust_revision, root FROM derived_head;
INSERT INTO evaluation_input VALUES
    ('peer', 'concurrent', 'trust-v1', 'profile-require-single-head-v1');
INSERT INTO transition_log VALUES ('peer', 5, 'derive-headset', '-', 'concurrent-heads');
SQL

cat "$experiment/apply-merge.sql" | sqlite3 -batch "$peer_a"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',6,'peer-a-complete','e46-r3','local-only');"
sqlite3 -batch -noheader "$peer_a" < "$experiment/export-r3.sql" > "$tmp/r3.sql"
sqlite3 -batch "$peer_b" < "$tmp/r3.sql"
sqlite3 -batch "$peer_a" "INSERT INTO transition_log VALUES ('peer',7,'exchange-merge','e46-r3','synchronized');"
test "$(sqlite3 -batch -noheader "$peer_b" "SELECT COUNT(*) FROM publication WHERE publication='e46-p3';")" = 1

sqlite3 -batch "$peer_a" <<'SQL'
INSERT INTO snapshot_head
SELECT 'peer', 'final', authority_domain, trust_revision, root FROM derived_head;
INSERT INTO evaluation_input VALUES
    ('peer', 'final', 'trust-v1', 'profile-require-single-head-v1');
INSERT INTO transition_log VALUES ('peer', 8, 'derive-headset', '-', 'e46-r3');
SQL

report()
{
    evaluator=$1
    actual=$2
    {
        printf "ATTACH DATABASE '%s' AS l;\n" "$local_db"
        printf "ATTACH DATABASE '%s' AS p;\n" "$peer_a"
        cat "$evaluator"
    } | sqlite3 -batch -noheader -tabs :memory: > "$actual"
}

assert_actual()
{
    label=$1
    expected=$2
    actual=$3
    if diff -u "$expected" "$actual"
    then
        printf 'ok %s\n' "$label"
    else
        printf 'not ok %s (output mismatch)\n' "$label" >&2
        exit 1
    fi
}

transition_actual=$tmp/transition.actual
published_actual=$tmp/published.actual
comparison_actual=$tmp/comparison.actual
input_actual=$tmp/input.actual
report "$experiment/evaluate-transition-ledger.sql" "$transition_actual"
report "$experiment/evaluate-published-observations.sql" "$published_actual"
report "$comparison_evaluator" "$comparison_actual"
report "$experiment/evaluate-input-revisions.sql" "$input_actual"

assert_actual e46-transition-ledger "$experiment/expected-transition-ledger.tsv" "$transition_actual"
assert_actual e46-published-observations "$experiment/expected-published-observations.tsv" "$published_actual"
assert_actual "$comparison_label" "$experiment/expected-final-comparison.tsv" "$comparison_actual"
assert_actual e46-evaluation-input-revisions "$experiment/expected-evaluation-input-revisions.tsv" "$input_actual"

echo '4 e46 executor relations passed'

