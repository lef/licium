#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: execute C01 same-ID different-bytes through the filesystem sync contract
# Globals: E140_MUTANT may select the RV21 collision mutation
# Arguments: fresh collision work directory
# Outputs: deterministic C01 control relation
# Returns: zero for the expected normal or declared mutant path and nonzero otherwise
# State Effects: creates sender, receiver, cuts, and session state under the work directory
# Idempotency: each fresh work directory yields the same normalized control row
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
backend="$root/../six-peer-conflict/bin/backend.sh"
sync="$root/../filesystem-sync-contract/bin/sync.sh"
work=${1:?work required}
mkdir -p "$work"
receiver="$work/C"; sender="$work/B"
"$backend" init "$receiver" sqlite
"$backend" init "$sender" flatfile
printf 'def-known\tdefinition\tschema-v1\tsemantics\tsem-v1\t-\t-\t-\t-\t-\n' >"$work/canonical.tsv"
"$backend" ingest "$receiver" "$work/canonical.tsv"
printf 'def-aaa-valid\tdefinition\tschema-v2\tsemantics\tsem-v2\t-\t-\t-\t-\t-\n' >"$work/prefix.tsv"
printf 'def-known\tdefinition\tschema-v1\tsemantics\tsem-v9\t-\t-\t-\t-\t-\n' >"$work/collision.tsv"
awk '1' "$work/prefix.tsv" "$work/collision.tsv" >"$work/sender.tsv"
"$backend" ingest "$sender" "$work/sender.tsv"
mkdir -p "$work/cuts"
"$sync" cut "$sender" "$work/cuts/B" c01-B
"$sync" cut "$receiver" "$work/cuts/C" c01-C
"$sync" plan "$work/cuts/B" "$work/cuts/C" "$work/session" B C
status=OBJECT_ID_COLLISION
if "$sync" transfer "$work/session" "$receiver" all normal >"$work/out" 2>"$work/err"; then
    if [ "${E140_MUTANT:-none}" != RV21 ]; then
        printf '%s\n' E146_COLLISION_ACCEPTED >&2
        exit 1
    fi
    status=OBJECT_REPLACED
    session_state=$(sed -n '1p' "$work/session/state")
    complete=1
else
    [ "${E140_MUTANT:-none}" != RV21 ] || { sed -n '1p' "$work/err" >&2; exit 1; }
    grep -F SYNC_OBJECT_ID_VARIANT "$work/err" >/dev/null
    session_state=$(sed -n '1p' "$work/session/state")
    complete=0; [ "$session_state" != complete ]
fi
"$backend" export "$receiver" >"$work/final.tsv"
unchanged=$(awk -F '\t' '$1=="def-known"&&$5=="sem-v1"{print 1}' "$work/final.tsv")
prefix=$(awk -F '\t' '$1=="def-aaa-valid"{print $1}' "$work/final.tsv")
printf 'control\tprefix_added\tstatus\tcanonical_unchanged\tsession\tcomplete_transfer_receipt\n'
printf 'C01\t%s\t%s\t%s\t%s\t%s\n\n' "$prefix" "$status" "${unchanged:-0}" "$session_state" "$complete"
