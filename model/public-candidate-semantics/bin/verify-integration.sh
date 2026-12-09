#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: connect retained actual OIDC and M2M Evidence artifacts through an adapter into the E162 capstone
# Globals: NODE22 may select the pinned Node executable used by the retained proof
# Arguments: none
# Outputs: delegated markers followed by E156_E164_INTEGRATION_VALID
# Returns: zero only when retained protocol checks and the connected capstone observation pass
# State Effects: creates only delegated temporary state and loopback listeners
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E156_INTEGRATION_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd -- "$project_dir/../.." && pwd)
protocol_dir=$repo_dir/model/protocol-neutral-evidence
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e162-integration.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
sh "$bin_dir/verify-quick.sh"
sh "$protocol_dir/verify.sh"

# Produce a fresh retained actual OIDC Authorization Code + PKCE artifact and
# verified M2M Evidence, then feed those exact bytes into the capstone adapter.
sh "$protocol_dir/bin/run.sh" "$work/protocol"
sh "$bin_dir/verify-protocol-mapping-controls.sh" \
    "$work/protocol/evidence-combined.tsv" \
    "$project_dir/fixtures/e162-capstone-mapping-policy.tsv" \
    "$work/e162-actual-mapping.tsv"
LICIUM_EVIDENCE_MAPPING_FIXTURE="$work/e162-actual-mapping.tsv" \
    sh "$bin_dir/evaluate-posix.sh" "$work/capstone" >/dev/null
sh "$bin_dir/assert.sh" "$project_dir/expected/e162-evidence.tsv" \
    "$work/capstone/e162-evidence.tsv"
awk -F '\t' 'NR==2 && $4==1 && $5==2 && $6==2 && $7==0 {ok=1} END{exit !ok}' \
    "$work/capstone/e162-evidence.tsv"
printf 'E162_ACTUAL_PROTOCOL_CAPSTONE_VALID evidence_occurrences=2 protocol_vocabulary=0\n'
printf 'E156_E164_INTEGRATION_VALID\n'
