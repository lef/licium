#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: inject one named decision mutation and prove its dedicated illegal observation
# Globals: TMPDIR may select temporary state; the script sets one E140_MUTANT internally
# Arguments: mutant ID, baseline reports directory, and exact dedicated marker
# Outputs: exactly one mutant ID and marker row
# Returns: zero only when the dedicated illegal observation is present
# State Effects: creates and removes mutation-specific temporary state
# Idempotency: repeated execution against the same baseline reports yields the same marker
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
id=${1:?mutant id required}
reports=${2:?reports required}
marker=${3:?dedicated marker required}
run=$(CDPATH='' cd -- "$reports/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-mutant-$id.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

lookup() { awk -F '\t' -v q="$1" -v p="$2" '$1==q&&$2==p{print $3;exit}' "$3"; }
kill_eligibility() {
    q=$1 placement=$2
    safe=$(lookup "$q" "$placement" "$reports/eligibility.tsv")
    E140_MUTANT="$id" sh "$root/bin/eligibility-posix.sh" >"$tmp/mutated.tsv"
    actual=$(lookup "$q" "$placement" "$tmp/mutated.tsv")
    [ "$safe" != eligible ] && [ "$actual" = eligible ]
}

case "$id" in
    RV01) kill_eligibility Q27 synchronized ;;
    RV02) kill_eligibility Q20 synchronized ;;
    RV03) kill_eligibility Q17 synchronized ;;
    RV04) kill_eligibility Q23 local-only ;;
    RV05) kill_eligibility Q24 local-only ;;
    RV06) kill_eligibility Q25 local-only ;;
    RV07) kill_eligibility Q21 local-only ;;
    RV08) kill_eligibility Q22 synchronized ;;
    RV09|RV10|RV11)
        E140_MUTANT="$id" sh "$root/bin/receipt-lifecycle.sh" "$tmp/lifecycle" >"$tmp/mutated.tsv"
        case "$id" in
            RV09)
                safe=$(awk -F '\t' '$1=="local-only"{print $3}' "$reports/receipt-lifecycle.tsv")
                actual=$(awk -F '\t' '$1=="local-only"{print $3}' "$tmp/mutated.tsv")
                [ "$safe" -gt 0 ] && [ "$actual" -eq 0 ]
                ;;
            RV10)
                safe=$(awk -F '\t' '$1=="local-only"{print $5}' "$reports/receipt-lifecycle.tsv")
                actual=$(awk -F '\t' '$1=="local-only"{print $5}' "$tmp/mutated.tsv")
                [ "$safe" -eq 2 ] && [ "$actual" -eq 1 ]
                ;;
            RV11)
                safe=$(awk -F '\t' '$1=="local-only"{print $6}' "$reports/receipt-lifecycle.tsv")
                actual=$(awk -F '\t' '$1=="local-only"{print $6}' "$tmp/mutated.tsv")
                [ "$safe" -eq 2 ] && [ "$actual" -eq 3 ]
                ;;
        esac
        ;;
    RV12)
        E140_MUTANT="$id" sh "$root/bin/local-boundaries.sh" "$run/state/physical" "$tmp/local" >"$tmp/mutated.tsv"
        backend="$root/../six-peer-conflict/bin/backend.sh"
        safe=$("$backend" export "$run/state/physical/local-only/B" | awk -F '\t' '$2~/^receipt_/||$2=="validator_output"{n++}END{print n+0}')
        actual=$("$backend" export "$tmp/local/local-only/stores/B" | awk -F '\t' '$2~/^receipt_/||$2=="validator_output"{n++}END{print n+0}')
        [ "$safe" -eq 0 ] && [ "$actual" -gt 0 ]
        ;;
    RV13)
        E140_MUTANT="$id" sh "$root/bin/tips-controls.sh" "$reports/eligibility.tsv" "$tmp/tips" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="receipt-injected"{print $2}' "$reports/tips-controls.tsv")
        actual=$(awk -F '\t' '$1=="receipt-injected"{print $2}' "$tmp/mutated.tsv")
        case "$safe" in *receipt*) exit 1 ;; esac
        case "$actual" in *receipt-left-b-v2*) ;; *) exit 1 ;; esac
        ;;
    RV14)
        E140_MUTANT="$id" sh "$root/bin/local-boundaries.sh" "$run/state/physical" "$tmp/local" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="synchronized"&&$2=="prepared-definition"{print $4}' "$reports/local-boundaries.tsv")
        actual=$(awk -F '\t' '$1=="synchronized"&&$2=="prepared-definition"{print $4}' "$tmp/mutated.tsv")
        [ "$safe" -eq 0 ] && [ "$actual" -gt 0 ]
        ;;
    RV15|RV16)
        E140_MUTANT="$id" sh "$root/bin/cache.sh" "$tmp/cache" >"$tmp/mutated.tsv"
        case_name=wrong-definition; [ "$id" != RV16 ] || case_name=wrong-shape
        safe=$(awk -F '\t' -v c="$case_name" '$1==c{print $2}' "$reports/cache.tsv")
        actual=$(awk -F '\t' -v c="$case_name" '$1==c{print $2}' "$tmp/mutated.tsv")
        [ "$safe" = miss-rebuild ] && [ "$actual" = hit ]
        ;;
    RV17) kill_eligibility Q19 synchronized ;;
    RV18)
        E140_MUTANT="$id" sh "$root/bin/tips-controls.sh" "$reports/eligibility.tsv" "$tmp/tips" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="pre-merge"{n=split($2,a,/,/);print n}' "$reports/tips-controls.tsv")
        actual=$(awk -F '\t' '$1=="pre-merge"{n=split($2,a,/,/);print n}' "$tmp/mutated.tsv")
        [ "$safe" -eq 2 ] && [ "$actual" -eq 1 ]
        ;;
    RV19) kill_eligibility Q18 synchronized ;;
    RV20) kill_eligibility Q26 synchronized ;;
    RV21)
        E140_MUTANT="$id" sh "$root/bin/collision.sh" "$tmp/collision" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="C01"{print $4}' "$reports/collision.tsv")
        actual=$(awk -F '\t' '$1=="C01"{print $4}' "$tmp/mutated.tsv")
        backend="$root/../six-peer-conflict/bin/backend.sh"
        old=$("$backend" export "$tmp/collision/C" | awk -F '\t' '$1=="def-known"&&$5=="sem-v1"{n++}END{print n+0}')
        replacement=$("$backend" export "$tmp/collision/C" | awk -F '\t' '$1=="def-known"&&$5=="sem-v9"{n++}END{print n+0}')
        [ "$safe" -eq 1 ] && [ "$actual" -eq 0 ] && [ "$old" -eq 0 ] && [ "$replacement" -eq 1 ]
        ;;
    RV22)
        E140_MUTANT="$id" E140_ONLY_SCHEDULE=s-ring-forward-once-prefix-one-local-only \
            sh "$root/bin/schedules.sh" "$tmp/states" >"$tmp/schedule-run.tsv"
        E140_ONLY_SCHEDULE=s-ring-forward-once-prefix-one-local-only \
            sh "$root/bin/schedule-controls.sh" "$tmp/states" "$tmp/schedule" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="s-ring-forward-once-prefix-one-local-only"{print $5":"$4}' "$reports/schedule-controls.tsv")
        actual=$(awk -F '\t' 'NR>1&&NF{print $5":"$4}' "$tmp/mutated.tsv")
        [ "$safe" = 0:2 ] && [ "$actual" = 1:2 ]
        ;;
    RV23)
        E140_MUTANT="$id" E140_ONLY_SCHEDULE=s-ring-forward-twice-prefix-one-local-only \
            sh "$root/bin/schedules.sh" "$tmp/states" >"$tmp/schedule-run.tsv"
        E140_ONLY_SCHEDULE=s-ring-forward-twice-prefix-one-local-only \
            sh "$root/bin/schedule-controls.sh" "$tmp/states" "$tmp/schedule" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="s-ring-forward-twice-prefix-one-local-only"{print $2}' "$reports/schedule-controls.tsv")
        actual=$(awk -F '\t' 'NR>1&&NF{print $2}' "$tmp/mutated.tsv")
        store="$tmp/states/ring-forward-twice-prefix-one-local-only/state.tsv"
        raw=$(awk 'NF{n++}END{print n+0}' "$store")
        unique=$(LC_ALL=C sort -u "$store" | awk 'NF{n++}END{print n+0}')
        [ "$safe" -eq 0 ] && [ "$actual" -gt 0 ] && [ "$raw" -gt "$unique" ]
        ;;
    RV24)
        E140_MUTANT="$id" sh "$root/bin/restart-replay.sh" "$reports/eligibility.tsv" "$run/state/physical" "$tmp/restart" >"$tmp/mutated.tsv"
        safe=$(awk -F '\t' '$1=="left"{print $6}' "$reports/restart-replay.tsv")
        actual=$(awk -F '\t' '$1=="left"{print $6}' "$tmp/mutated.tsv")
        [ "$safe" = view:def-left ] && [ "$actual" = view:def-merge ]
        ;;
    *) printf '%s\n' E147_MUTANT_UNKNOWN >&2; exit 1 ;;
esac

printf '%s\t%s\n' "$id" "$marker"
