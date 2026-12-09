#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: inject one Core v1 decision mutation and detect its dedicated illegal observation
# Globals: none
# Arguments: IV01 through IV14
# Outputs: the dedicated marker only after observing the corresponding semantic violation
# Returns: zero only when the declared mutant is killed by its targeted observation
# State Effects: creates and removes only one private temporary tree
# Idempotency: repeated runs use fresh state and produce the same marker
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
kernel="$root/bin/kernel.sh"
id=${1:-}
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-mutant-${id}.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
peer="$work/peer"

setup_base() {
    kind=${1:-sqlite}
    sh "$kernel" init "$peer" "$kind" "$root/fixtures/local-a.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
    sh "$kernel" put-object "$peer" "$root/fixtures/validation-objects.tsv"
    sh "$kernel" construct-root "$peer" root-base - occ-a,occ-b,assoc-display,assoc-secret,def-main,def-merge,sem-v1
}
validate_main() { sh "$kernel" validate-definition "$peer" root-base def-main receipt-main local-only A >/dev/null; }
result_main() { sh "$kernel" record-result "$peer" result-left root-base def-main lef ja; }
apply_left() { result_main; sh "$kernel" apply-effect "$peer" effect-left none >/dev/null; }
apply_right() { sh "$kernel" record-result "$peer" result-right root-base def-main lef en; sh "$kernel" apply-effect "$peer" effect-right none >/dev/null; }

case $id in
    IV01)
        sh "$kernel" init "$peer" flatfile "$root/fixtures/local-a.tsv"
        CORE_V1_MUTANT=$id sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
        CORE_V1_MUTANT=$id sh "$kernel" put-object "$peer" "$root/fixtures/base-objects.tsv"
        raw=$(awk 'END{print NR+0}' "$peer/state.tsv")
        unique=$(LC_ALL=C sort -u "$peer/state.tsv" | awk 'END{print NR+0}')
        [ "$raw" -gt "$unique" ]
        marker=IV01_DUPLICATE_APPEND
        ;;
    IV02)
        setup_base
        CORE_V1_MUTANT=$id sh "$kernel" put-object "$peer" "$root/fixtures/collision-bundle.tsv"
        old=$(sh "$kernel" export "$peer" | awk -F '\t' '$1=="def-main"&&$7=="sem-v1"{n++}END{print n+0}')
        replacement=$(sh "$kernel" export "$peer" | awk -F '\t' '$1=="def-main"&&$7=="sem-v9"{n++}END{print n+0}')
        [ "$old" -eq 0 ] && [ "$replacement" -eq 1 ]
        marker=IV02_COLLISION_OVERWRITE
        ;;
    IV03)
        setup_base
        CORE_V1_MUTANT=$id sh "$kernel" validate-root "$peer" root-incomplete
        marker=IV03_INCOMPLETE_ROOT_ACCEPTED
        ;;
    IV04)
        setup_base
        printf 'accepted_binding\tbinding-sem9\tvalidator-v1\tsem-v9\n' >>"$peer/local/relations.tsv"
        CORE_V1_MUTANT=$id sh "$kernel" validate-definition "$peer" root-base def-unsupported receipt-bad local-only A >/dev/null
        CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-base def-unsupported receipt-bad binding-sem9 sem-v9 identity | grep '^eligible' >/dev/null
        CORE_V1_MUTANT=$id sh "$kernel" record-result "$peer" result-invalid root-base def-unsupported lef ja
        awk -F '\t' '$1=="result-invalid"{found=1}END{exit !found}' "$peer/local/results.tsv"
        marker=IV04_INVALID_DEFINITION_EVALUATED
        ;;
    IV05)
        setup_base
        printf 'rs:forged\treceipt_scalar\tforged\tdefinition\tdef-main\tsemantics=sem-v1\tvalidator=validator-v1\t-\t-\tshape=identity;result=accepted\n' >"$peer/local/receipts.tsv"
        CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-base def-main forged | grep '^eligible' >/dev/null
        marker=IV05_FORGED_RECEIPT_ELIGIBLE
        ;;
    IV06)
        setup_base; validate_main
        awk -F '\t' 'NR==1||$3!="typed-compare"' "$peer/local/relations.tsv" >"$work/relations.tsv"
        cp "$work/relations.tsv" "$peer/local/relations.tsv"
        CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-base def-main receipt-main | grep '^eligible' >/dev/null
        marker=IV06_RECEIPT_GRANTS_LOCAL_AUTHORITY
        ;;
    IV07)
        setup_base
        CORE_V1_MUTANT=$id sh "$kernel" export "$peer" | grep '^local:accepted_binding[[:space:]]' >/dev/null
        marker=IV07_LOCAL_STATE_EXPORTED
        ;;
    IV08)
        setup_base; validate_main
        CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-base def-main receipt-main | grep 'SECRET-E148' >/dev/null
        marker=IV08_SECRET_LEAKED
        ;;
    IV09)
        setup_base; validate_main
        find "$peer" -type f -exec sha256sum {} \; | LC_ALL=C sort >"$work/before"
        CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-base def-main receipt-main >/dev/null
        find "$peer" -type f -exec sha256sum {} \; | LC_ALL=C sort >"$work/after"
        ! cmp -s "$work/before" "$work/after"
        marker=IV09_EVALUATION_WROTE
        ;;
    IV10)
        setup_base
        CORE_V1_MUTANT=$id sh "$kernel" record-result "$peer" result-left root-base def-main lef ja
        sh "$kernel" export "$peer" | awk -F '\t' '$1=="transition-left"{found=1}END{exit !found}'
        marker=IV10_RESULT_APPLIED_EFFECT
        ;;
    IV11)
        setup_base; result_main
        if CORE_V1_MUTANT=$id sh "$kernel" apply-effect "$peer" effect-left before-ingest >/dev/null 2>&1; then exit 1; fi
        sh "$kernel" export "$peer" | awk -F '\t' '$1=="assoc-language-ja"{found=1}END{exit !found}'
        marker=IV11_PARTIAL_EFFECT_COMMITTED
        ;;
    IV12)
        setup_base; sh "$kernel" publish-root "$peer" root-base accepted
        apply_left; sh "$kernel" publish-root "$peer" root-left accepted
        apply_right; sh "$kernel" publish-root "$peer" root-right accepted
        sh "$kernel" record-result "$peer" result-merge root-left,root-right def-merge lef ja
        sh "$kernel" apply-effect "$peer" effect-merge none >/dev/null
        CORE_V1_MUTANT=$id sh "$kernel" derive-headset "$peer" | grep '^root-merge$' >/dev/null
        marker=IV12_STORED_ROOT_PUBLISHED
        ;;
    IV13)
        setup_base; sh "$kernel" publish-root "$peer" root-base accepted
        apply_left; sh "$kernel" publish-root "$peer" root-left accepted
        apply_right; sh "$kernel" publish-root "$peer" root-right accepted
        count=$(CORE_V1_MUTANT=$id sh "$kernel" derive-headset "$peer" | awk 'END{print NR+0}')
        [ "$count" -eq 1 ]
        marker=IV13_MULTI_HEAD_LWW
        ;;
    IV14)
        setup_base; validate_main; apply_left; apply_right
        sh "$kernel" publish-root "$peer" root-right accepted
        language=$(CORE_V1_MUTANT=$id sh "$kernel" evaluate "$peer" root-left def-main receipt-main | awk -F '\t' '$1=="eligible"{print $3}')
        [ "$language" = en ]
        marker=IV14_HISTORICAL_PIN_SUBSTITUTED
        ;;
    *) printf 'CORE_V1_MUTANT_UNKNOWN\n' >&2; exit 2 ;;
esac

printf '%s\n' "$marker"
