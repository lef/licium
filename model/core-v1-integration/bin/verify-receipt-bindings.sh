#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: verify that Evaluation binds a complete Receipt to Definition, Semantics, validator, and shape
# Globals: TMPDIR may select the temporary-files parent
# Arguments: none
# Outputs: one exact-relation assertion and a stable success marker
# Returns: zero only when every Receipt binding control matches the frozen relation
# State Effects: creates and removes only a fresh temporary state root
# Idempotency: repeated runs use fresh state and produce the same portable report
set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
kernel="$root/bin/kernel.sh"
assert="$root/bin/assert.sh"
cases="$root/fixtures/receipt-binding-cases.tsv"
expected="$root/expected/receipt-binding-controls.tsv"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-receipt-bindings.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

receipt_field() {
    _file=$1 _receipt=$2 _kind=$3 _field=$4
    awk -F '\t' -v receipt="$_receipt" -v kind="$_kind" -v field="$_field" '
        $2 == kind && $3 == receipt {print $field; found=1; exit}
        END {if (!found) exit 1}
    ' "$_file"
}

printf 'case_id\tresult\n' >"$work/report.tsv"
sed -n '2,$p' "$cases" >"$work/cases.tsv"
printf '' >"$work/rows.tsv"
while IFS="$tab" read -r case_id receipt_definition request_definition receipt_semantics \
        request_semantics receipt_validator binding_validator receipt_shape request_shape _expected_result; do
    peer="$work/peer-$case_id"
    receipt="receipt-$case_id"
    sh "$kernel" init "$peer" sqlite "$root/fixtures/local-a.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
    sh "$kernel" construct-root "$peer" root-base - \
        occ-a,occ-b,assoc-display,assoc-secret,def-main,def-merge,sem-v1
    sh "$kernel" validate-definition "$peer" root-base "$receipt_definition" \
        "$receipt" local-only validator-test >/dev/null

    inventory="$work/$case_id.receipt.tsv"
    sed -n 'p' "$peer/local/receipts.tsv" >"$inventory"
    actual_definition=$(receipt_field "$inventory" "$receipt" receipt_scalar 5)
    actual_semantics=$(receipt_field "$inventory" "$receipt" receipt_scalar 6)
    actual_semantics=${actual_semantics#semantics=}
    actual_validator=$(receipt_field "$inventory" "$receipt" receipt_scalar 7)
    actual_validator=${actual_validator#validator=}
    actual_shape=$(receipt_field "$inventory" "$receipt" receipt_scalar 10)
    actual_shape=${actual_shape#shape=}
    actual_shape=${actual_shape%%;*}
    if [ "$actual_definition" != "$receipt_definition" ] || \
       [ "$actual_semantics" != "$receipt_semantics" ] || \
       [ "$actual_validator" != "$receipt_validator" ] || \
       [ "$actual_shape" != "$receipt_shape" ]; then
        printf 'CORE_V1_RECEIPT_FIXTURE_MISMATCH: %s\n' "$case_id" >&2
        exit 1
    fi

    binding=$(awk -F '\t' -v validator="$binding_validator" -v semantics="$receipt_semantics" '
        NR > 1 && $1 == "accepted_binding" && $3 == validator && $4 == semantics {print $2; found=1; exit}
        END {if (!found) exit 1}
    ' "$peer/local/relations.tsv") || {
        printf 'CORE_V1_BINDING_FIXTURE_MISSING: %s\n' "$case_id" >&2
        exit 1
    }

    result=$(sh "$kernel" evaluate "$peer" root-base "$request_definition" "$receipt" \
        "$binding" "$request_semantics" "$request_shape" |
        awk -F '\t' 'NR==1 {print ($1 == "eligible" ? "eligible" : $2)}')
    [ -n "$result" ] || {
        printf 'CORE_V1_RECEIPT_CONTROL_EMPTY: %s\n' "$case_id" >&2
        exit 1
    }
    printf '%s\t%s\n' "$case_id" "$result" >>"$work/rows.tsv"
done <"$work/cases.tsv"
LC_ALL=C sort "$work/rows.tsv" >>"$work/report.tsv"

sh "$assert" "$work/report.tsv" "$expected"
printf 'CORE_V1_RECEIPT_BINDINGS_VALID\n'
