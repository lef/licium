#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: verify Version-authority and claim-document boundaries for E165-E169
# Globals: none
# Arguments: none
# Outputs: E165_E169_GOVERNANCE_VALID
# Returns: zero only when authority, claim, Results, and Audit boundaries are present
# State Effects: none
# Idempotency: repeated checks change no tracked state
set -eu

[ "$#" -eq 0 ] || { printf 'E165_GOVERNANCE_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
ledger=$component/VERSION-AUTHORITY.tsv
claims=$component/CLAIM-EVIDENCE.tsv

for path in "$ledger" "$claims" "$repo/model/RESULTS-E165-E169.md" \
    "$repo/model/RESULTS-E165-E169.en.md" "$repo/model/EXIT-AUDIT-E165-E169.md"; do
    [ -f "$path" ] || { printf 'E165_GOVERNANCE_ARTIFACT_MISSING: %s\n' "$path" >&2; exit 1; }
done
awk -F '\t' '
    NR==1 { if(NF!=11) exit 2; next }
    $6!="NOT_STARTED" || $8!="NOT_STARTED" || $9!="NOT_AUTHORIZED" ||
    $10!="NOT_AUTHORIZED" || $11!="NOT_AUTHORIZED" { exit 3 }
    { rows++ }
    END { exit rows==3 ? 0 : 4 }
' "$ledger"
awk -F '\t' -v repo="$repo" '
    NR==1 { if(NF!=6) exit 2; next }
    !seen[$1]++ && ($3=="GREEN" || $3=="PENDING" || $3=="NOT_CLAIMED" ||
                    $3=="CORRECTED_PENDING_REVIEW" || $3=="REVISE") {
        cmd="test -f \"" repo "/" $4 "\""; if(system(cmd)!=0) exit 3; rows++
    }
    END { exit rows>=13 ? 0 : 4 }
' "$claims"
grep -F 'Version freeze' "$repo/model/RESULTS-E165-E169.md" >/dev/null
grep -F 'Version freeze' "$repo/model/RESULTS-E165-E169.en.md" >/dev/null
grep -F 'NOT_AUTHORIZED' "$repo/model/EXIT-AUDIT-E165-E169.md" >/dev/null
printf 'E165_E169_GOVERNANCE_VALID\n'
