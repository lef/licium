#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: validate the frozen living-test inventory and every referenced local artifact
# Globals: LC_ALL is fixed for deterministic validation and diagnostics
# Arguments: none
# Outputs: one stable validation summary
# Returns: zero only for an exact, closed, fully resolved inventory
# State Effects: none
# Idempotency: repeated validation of the same tree is stable
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 0 ] || {
    printf 'CORE_V1_LIVING_TESTS_USAGE\n' >&2
    exit 2
}

bin_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd "$project_dir/../.." && pwd)
manifest=$project_dir/fixtures/living-tests.tsv

[ -f "$manifest" ] && [ -r "$manifest" ] || {
    printf 'CORE_V1_LIVING_TESTS_MANIFEST_MISSING: %s\n' "$manifest" >&2
    exit 1
}

rows=$(
    awk -F '\t' '
        function reject(marker, detail) {
            printf "%s: line=%d %s\n", marker, NR, detail > "/dev/stderr"
            exit 1
        }

        BEGIN {
            header = "suite_id\tentrypoint\tclaims\tpositive_witness\tnegative_witness\ttarget_decision\tfailure_postcondition\tcurrent_disposition\tproposed_disposition\tparity_evidence\tretirement_reason\ttier"
        }

        NR == 1 {
            if ($0 != header)
                reject("CORE_V1_LIVING_TESTS_HEADER", "expected exact 12-column header")
            next
        }

        {
            if (NF != 12)
                reject("CORE_V1_LIVING_TESTS_COLUMNS", "expected=12 actual=" NF)

            for (i = 1; i <= 12; i++) {
                if ($i == "")
                    reject("CORE_V1_LIVING_TESTS_EMPTY", "column=" i)
                if ($i == "-" && i != 10 && i != 11)
                    reject("CORE_V1_LIVING_TESTS_DASH", "column=" i)
            }

            if ($1 !~ /^[a-z0-9][a-z0-9-]*$/)
                reject("CORE_V1_LIVING_TESTS_SUITE_ID", "value=" $1)
            if (seen[$1]++)
                reject("CORE_V1_LIVING_TESTS_DUPLICATE_SUITE", "value=" $1)
            if (seen_entrypoint[$2]++)
                reject("CORE_V1_LIVING_TESTS_DUPLICATE_ENTRYPOINT", "value=" $2)

            if ($8 !~ /^(retained|refactored|superseded|retired)$/)
                reject("CORE_V1_LIVING_TESTS_CURRENT_DISPOSITION", "value=" $8)
            if ($9 !~ /^(retained|refactored|superseded|retired)$/)
                reject("CORE_V1_LIVING_TESTS_PROPOSED_DISPOSITION", "value=" $9)
            if ($12 !~ /^(quick|extended|extended-heavy|integration)$/)
                reject("CORE_V1_LIVING_TESTS_TIER", "value=" $12)

            if (($9 == "refactored" || $9 == "superseded") && $10 == "-")
                reject("CORE_V1_LIVING_TESTS_PARITY_REQUIRED", "suite=" $1)
            if ($9 == "retired" && $11 == "-")
                reject("CORE_V1_LIVING_TESTS_RETIREMENT_REASON_REQUIRED", "suite=" $1)
            if ($9 != "retired" && $11 != "-")
                reject("CORE_V1_LIVING_TESTS_RETIREMENT_REASON_UNEXPECTED", "suite=" $1)

            count++
            if ($8 == "retained") {
                retained++
                tier_count[$12]++
            }
        }

        END {
            if (NR == 0)
                reject("CORE_V1_LIVING_TESTS_HEADER", "manifest is empty")
            if (count == 0)
                reject("CORE_V1_LIVING_TESTS_ROWS", "expected at least one inventory row")
            if (retained != 14)
                reject("CORE_V1_LIVING_TESTS_RETAINED_COUNT", "expected=14 actual=" retained)
            if (tier_count["quick"] != 1 || tier_count["integration"] != 1 ||
                tier_count["extended"] != 10 || tier_count["extended-heavy"] != 2) {
                detail = "quick=" tier_count["quick"] " integration=" tier_count["integration"]
                detail = detail " extended=" tier_count["extended"]
                detail = detail " extended-heavy=" tier_count["extended-heavy"]
                reject("CORE_V1_LIVING_TESTS_TIER_COUNTS", detail)
            }
            if (count > 0)
                print count
        }
    ' "$manifest"
) || exit 1

valid_ref() {
    case $1 in
        /* | .. | ../* | */.. | */../*) return 1 ;;
        *) return 0 ;;
    esac
}

ref_exists() {
    [ -f "$1" ] || [ -d "$1" ]
}

awk -F '\t' 'NR > 1 { print NR "\t" $1 "\t" $2 "\t" $4 "\t" $5 "\t" $10 }' "$manifest" |
while IFS="$(printf '\t')" read -r line suite entrypoint positive negative evidence; do
    for ref in "$entrypoint" "$positive" "$negative"; do
        if ! valid_ref "$ref"; then
            printf 'CORE_V1_LIVING_TESTS_REF_INVALID: line=%s suite=%s ref=%s\n' \
                "$line" "$suite" "$ref" >&2
            exit 1
        fi
        if ! ref_exists "$repo_dir/$ref"; then
            printf 'CORE_V1_LIVING_TESTS_REF_MISSING: line=%s suite=%s ref=%s\n' \
                "$line" "$suite" "$ref" >&2
            exit 1
        fi
    done

    if [ ! -f "$repo_dir/$entrypoint" ]; then
        printf 'CORE_V1_LIVING_TESTS_ENTRYPOINT_NOT_FILE: line=%s suite=%s ref=%s\n' \
            "$line" "$suite" "$entrypoint" >&2
        exit 1
    fi

    case $evidence in
        - | pending) ;;
        *)
            if ! valid_ref "$evidence"; then
                printf 'CORE_V1_LIVING_TESTS_EVIDENCE_INVALID: line=%s suite=%s ref=%s\n' \
                    "$line" "$suite" "$evidence" >&2
                exit 1
            fi
            if ! ref_exists "$repo_dir/$evidence"; then
                printf 'CORE_V1_LIVING_TESTS_EVIDENCE_MISSING: line=%s suite=%s ref=%s\n' \
                    "$line" "$suite" "$evidence" >&2
                exit 1
            fi
            ;;
    esac
done

printf 'CORE_V1_LIVING_TESTS_VALID\trows=%s\n' "$rows"
for tier in quick integration extended extended-heavy; do
    sh "$bin_dir/run-living-test-tier.sh" plan "$tier"
done
printf 'CORE_V1_LIVING_TEST_ROUTING_VALID\tretained=14\n'
