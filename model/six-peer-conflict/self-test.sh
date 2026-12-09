#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: dynamically exercise and reject all sixteen E74-E80 forbidden outcomes
# Globals: none
# Arguments: none
# Outputs: one rejection receipt per control and E74_E80_SELF_TEST_VALID
# Returns: zero only when every forbidden outcome is observably rejected
# State Effects: creates and removes isolated peer and scenario workspaces
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
backend="$project_root/bin/backend.sh"
evaluate="$project_root/bin/evaluate.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM

pass_control() { printf 'REJECTED\t%s\n' "$1"; }
fail_control() { printf 'FALSE_GREEN\t%s\n' "$1" >&2; exit 1; }

"$project_root/bin/scenario.sh" "$work/scenario" >/dev/null
reports="$work/scenario/reports"
peers="$work/scenario/peers"

"$backend" init "$work/alias" sqlite
if "$backend" init "$work/alias" flatfile >"$work/out" 2>"$work/err"; then
    fail_control E74_BACKEND_ALIAS
fi
grep -q E74_BACKEND_ALIAS "$work/err" || fail_control E74_BACKEND_ALIAS
pass_control E74_BACKEND_ALIAS

"$backend" init "$work/duplicate" flatfile
"$backend" ingest "$work/duplicate" "$project_root/fixtures/base.tsv"
before=$("$backend" count "$work/duplicate")
"$backend" ingest "$work/duplicate" "$project_root/fixtures/base.tsv"
after=$("$backend" count "$work/duplicate")
[ "$before" = "$after" ] || fail_control E75_DUPLICATE_CHANGED_STATE
pass_control E75_DUPLICATE_CHANGED_STATE

printf '%s\n' \
    'fact-probe	fact	alice	probe	new	line-probe	-	-	-	-' \
    'g0	fact	alice	role	changed	line-role	-	-	-	-' \
    >"$work/collision.tsv"
if "$backend" ingest "$work/duplicate" "$work/collision.tsv" >"$work/out" 2>"$work/err"; then
    fail_control E75_OBJECT_ID_COLLISION_ACCEPTED
fi
grep -q E75_OBJECT_ID_COLLISION "$work/err" || fail_control E75_OBJECT_ID_COLLISION_ACCEPTED
pass_control E75_OBJECT_ID_COLLISION_ACCEPTED

if "$backend" export "$work/duplicate" | grep -q '^fact-probe'; then
    fail_control E75_PARTIAL_BUNDLE_APPLIED
fi
pass_control E75_PARTIAL_BUNDLE_APPLIED

"$backend" init "$work/order-a" sqlite
"$backend" init "$work/order-b" flatfile
LC_ALL=C sort -r "$project_root/fixtures/base.tsv" >"$work/base-reverse.tsv"
"$backend" ingest "$work/order-a" "$project_root/fixtures/base.tsv"
"$backend" ingest "$work/order-b" "$work/base-reverse.tsv"
"$backend" export "$work/order-a" >"$work/order-a.tsv"
"$backend" export "$work/order-b" >"$work/order-b.tsv"
cmp "$work/order-a.tsv" "$work/order-b.tsv" || fail_control E75_DELIVERY_ORDER_CHANGED_RESULT
pass_control E75_DELIVERY_ORDER_CHANGED_RESULT

"$backend" init "$work/incomplete" flatfile
"$backend" ingest "$work/incomplete" "$project_root/fixtures/base.tsv"
printf '%s\n' 'r-incomplete	root	authority	-	-	-	-	r0	def-compatible,missing-object	-' >"$work/incomplete.tsv"
"$backend" ingest "$work/incomplete" "$work/incomplete.tsv"
if "$evaluate" conflicts "$work/incomplete" r-incomplete >"$work/out" 2>"$work/err"; then
    fail_control E76_INCOMPLETE_ROOT_PARTIAL_RESULT
fi
grep -q E76_INCOMPLETE_ROOT "$work/err" || fail_control E76_INCOMPLETE_ROOT_PARTIAL_RESULT
pass_control E76_INCOMPLETE_ROOT_PARTIAL_RESULT

"$backend" init "$work/dangling" sqlite
"$backend" ingest "$work/dangling" "$project_root/fixtures/base.tsv"
printf '%s\n' \
    'r-dangling	root	authority	-	-	-	-	r0	def-compatible,def-strict,x-dangling	-' \
    'x-dangling	retract	alice	role	admin	line-role	missing-grant	-	-	-' \
    >"$work/dangling.tsv"
"$backend" ingest "$work/dangling" "$work/dangling.tsv"
"$evaluate" conflicts "$work/dangling" r-dangling >"$work/dangling-result.tsv"
if grep -q conflict-grant-retract "$work/dangling-result.tsv"; then fail_control E76_DANGLING_RETRACTION_CONFLICT; fi
pass_control E76_DANGLING_RETRACTION_CONFLICT

grep -q '^compatible.*compatible$' "$reports/e76-conflicts.tsv" || fail_control E76_CONCURRENCY_ALWAYS_CONFLICT
pass_control E76_CONCURRENCY_ALWAYS_CONFLICT

cp "$reports/e76-conflicts.tsv" "$work/before-ambient.tsv"
printf '%s\n' 'def-latest	definition	-	-	-	-	-	-	-	conflict-all' >"$work/ambient.tsv"
"$backend" ingest "$peers/A" "$work/ambient.tsv"
source_heads=$("$evaluate" heads "$peers/A" root)
"$evaluate" conflicts "$peers/A" "$source_heads" >"$work/after-ambient.tsv"
cmp "$work/before-ambient.tsv" "$work/after-ambient.tsv" || fail_control E76_AMBIENT_DEFINITION
pass_control E76_AMBIENT_DEFINITION

awk -F '\t' '$2 != 6 || $3 != 6 { exit 1 } END { exit NR == 2 ? 0 : 1 }' "$reports/e77-observation-groups.tsv" || fail_control E77_OBSERVATION_COLLAPSE
pass_control E77_OBSERVATION_COLLAPSE
cut -f1 "$reports/e77-observation-groups.tsv" | LC_ALL=C sort -u | awk 'END { exit NR == 2 ? 0 : 1 }' || fail_control E77_SEMANTIC_GROUP_SPLIT
pass_control E77_SEMANTIC_GROUP_SPLIT

grep -q '^left	4	' "$reports/e78-resolution-conflict.tsv" && grep -q '^right	2	' "$reports/e78-resolution-conflict.tsv" || fail_control E78_RESOLUTION_LWW
pass_control E78_RESOLUTION_LWW
grep -q '^opaque-object	6	unresolved	' "$reports/e79-strategy-comparison.tsv" || fail_control E79_OPAQUE_FALSE_CONVERGENCE
pass_control E79_OPAQUE_FALSE_CONVERGENCE
grep -q '^coordinated	1	resolved-left	coordination-required$' "$reports/e79-strategy-comparison.tsv" || fail_control E79_COORDINATION_HIDDEN
pass_control E79_COORDINATION_HIDDEN

[ "$(grep -c '^historical	' "$reports/e80-final-replay.tsv")" -eq 3 ] || fail_control E80_HISTORY_LOST
pass_control E80_HISTORY_LOST
awk -F '\t' '$1=="restart" && $3=="stable" && $4==43 { n++ } END { exit n == 6 ? 0 : 1 }' "$reports/e80-final-replay.tsv" || fail_control E80_RESTART_DRIFT
pass_control E80_RESTART_DRIFT

printf '%s\n' E74_E80_SELF_TEST_VALID
