#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: verify staged Definition validation and absence of partial Receipt or Result artifacts
# Globals: TMPDIR may select the temporary-files parent
# Arguments: none
# Outputs: one exact-relation assertion and a stable success marker
# Returns: zero only when every validation case matches the frozen relation
# State Effects: creates and removes only a fresh temporary state root
# Idempotency: repeated runs use fresh state and produce the same portable report
set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
kernel="$root/bin/kernel.sh"
assert="$root/bin/assert.sh"
cases="$root/fixtures/validation-cases.tsv"
expected="$root/expected/validation-status.tsv"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-validation.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

failure_observation() {
    _message=$1
    case $_message in
        CORE_V1_ROOT_MISSING:*) printf 'Stored\tROOT_MISSING\n' ;;
        CORE_V1_ROOT_INCOMPLETE:*) printf 'Stored\tROOT_INCOMPLETE\n' ;;
        CORE_V1_DEFINITION_MISSING:*) printf 'Decoded\tDEFINITION_MISSING\n' ;;
        CORE_V1_DEFINITION_INVALID:*) printf 'Decoded\tDEFINITION_INVALID\n' ;;
        CORE_V1_SEMANTICS_UNSUPPORTED:*) printf 'WellFormed\tUNSUPPORTED_SEMANTICS\n' ;;
        *)
            printf 'CORE_V1_VALIDATION_UNEXPECTED_FAILURE: %s\n' "$_message" >&2
            return 1
            ;;
    esac
}

printf 'case_id\tstage\tstatus\treceipt_rows\tresult_rows\n' >"$work/report.tsv"
sed -n '2,$p' "$cases" >"$work/cases.tsv"
printf '' >"$work/rows.tsv"
while IFS="$tab" read -r case_id case_root definition _definition_kind _semantics \
        _expected_stage _expected_status _expected_receipts _expected_results; do
    peer="$work/peer-$case_id"
    sh "$kernel" init "$peer" sqlite "$root/fixtures/local-a.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/validation-objects.tsv"
    sh "$kernel" construct-root "$peer" root-base - \
        occ-a,occ-b,assoc-display,assoc-secret,def-main,def-merge,sem-v1

    if sh "$kernel" validate-definition "$peer" "$case_root" "$definition" \
            "receipt-$case_id" local-only validator-test >"$work/$case_id.out" 2>"$work/$case_id.err"; then
        stage=$(awk -F '\t' 'NR==1 {print $2}' "$work/$case_id.out")
        status=$(awk -F '\t' 'NR==1 {print toupper($3)}' "$work/$case_id.out")
        [ -n "$stage" ] && [ -n "$status" ] || {
            printf 'CORE_V1_VALIDATION_EMPTY_SUCCESS: %s\n' "$case_id" >&2
            exit 1
        }
    else
        message=$(sed -n '1p' "$work/$case_id.err")
        observation=$(failure_observation "$message") || exit 1
        stage=${observation%%"$tab"*}
        status=${observation#*"$tab"}
    fi

    receipt_rows=$(awk 'NF {n++} END {print n+0}' "$peer/local/receipts.tsv")
    result_rows=$(awk 'END {print (NR > 0 ? NR - 1 : 0)}' "$peer/local/results.tsv")
    printf '%s\t%s\t%s\t%s\t%s\n' \
        "$case_id" "$stage" "$status" "$receipt_rows" "$result_rows" >>"$work/rows.tsv"
done <"$work/cases.tsv"
LC_ALL=C sort "$work/rows.tsv" >>"$work/report.tsv"

sh "$assert" "$work/report.tsv" "$expected"
printf 'CORE_V1_VALIDATION_VALID\n'
