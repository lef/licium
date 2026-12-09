#!/bin/sh
# shellcheck shell=sh
# size-exception: one visible end-to-end lifecycle keeps causal and placement observations auditable together
# tier: 3
# role: domain
# SPEC: specs/kernel.md
# Description: execute one local-only or synchronized three-peer Core v1 end-to-end lifecycle
# Globals: CORE_V1_H2_CONTROL selects one declared targeted derivation control
# Arguments: PLACEMENT FRESH_OUTPUT_ROOT
# Outputs: portable reports below the explicit output root
# Returns: zero only when every operation and boundary assertion completes
# State Effects: creates only the fresh output root and its peer/session state
# Idempotency: two fresh output roots produce byte-identical portable reports
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
kernel="$root/bin/kernel.sh"
placement=${1:-}
out=${2:-}
control=${CORE_V1_H2_CONTROL:-none}
case $placement in local-only|synchronized) ;; *) printf 'CORE_V1_PLACEMENT_INVALID\n' >&2; exit 2;; esac
case $control in none|wrong-merge-choice|wrong-causal-link|occurrence-collapse) ;; *) printf 'CORE_V1_H2_CONTROL_INVALID\n' >&2; exit 2;; esac
[ -n "$out" ] && [ ! -e "$out" ] || { printf 'CORE_V1_OUTPUT_NOT_FRESH\n' >&2; exit 73; }
mkdir -p "$out/state" "$out/reports" "$out/sync"
A="$out/state/A"; B="$out/state/B"; C="$out/state/C"

sh "$kernel" init "$A" sqlite "$root/fixtures/local-a.tsv"
sh "$kernel" init "$B" flatfile "$root/fixtures/local-b.tsv"
sh "$kernel" init "$C" sqlite "$root/fixtures/local-c.tsv"
sh "$kernel" put-object "$A" "$root/fixtures/base-objects.tsv"
sh "$kernel" put-object "$A" "$root/fixtures/validation-objects.tsv"
base_parents=$(awk -F '\t' '$1=="root-base"{print $2}' "$root/fixtures/roots.tsv")
base_members=$(awk -F '\t' '$1=="root-base"{print $3}' "$root/fixtures/roots.tsv")
sh "$kernel" construct-root "$A" root-base "$base_parents" "$base_members"
sh "$kernel" publish-root "$A" root-base accepted
sh "$kernel" sync "$A" "$B" "$out/sync" base-a-b all normal >/dev/null
sh "$kernel" sync "$B" "$C" "$out/sync" base-b-c all reverse >/dev/null

eval_status() { sh "$kernel" evaluate "$1" "$2" "$3" "$4" | awk -F '\t' '{print ($1=="eligible"?"eligible":$2)}'; }
receipt_for() { if [ "$placement" = synchronized ]; then printf 'receipt-main'; else printf 'receipt-main-%s' "$1"; fi; }
record_fixture_result() {
    _peer=$1 _id=$2
    _roots=$(awk -F '\t' -v id="$_id" 'NR>1&&$1==id{print $3}' "$root/fixtures/results.tsv")
    _definition=$(awk -F '\t' -v id="$_id" 'NR>1&&$1==id{print $4}' "$root/fixtures/results.tsv")
    _display=$(awk -F '\t' -v id="$_id" 'NR>1&&$1==id{print $6}' "$root/fixtures/results.tsv")
    _language=$(awk -F '\t' -v id="$_id" 'NR>1&&$1==id{print $7}' "$root/fixtures/results.tsv")
    _status=$(awk -F '\t' -v id="$_id" 'NR>1&&$1==id{print $8}' "$root/fixtures/results.tsv")
    [ -n "$_roots" ] && [ -n "$_definition" ] || { printf 'CORE_V1_RESULT_FIXTURE_MISSING\n' >&2; exit 1; }
    sh "$kernel" record-result "$_peer" "$_id" "$_roots" "$_definition" "$_display" "$_language" "$_status"
}

ridA=$(receipt_for A); ridB=$(receipt_for B); ridC=$(receipt_for C)
sh "$kernel" validate-definition "$A" root-base def-main "$ridA" "$placement" A >/dev/null
if [ "$placement" = synchronized ]; then
    sh "$kernel" sync "$A" "$B" "$out/sync" receipt-a-b all normal >/dev/null
    sh "$kernel" sync "$B" "$C" "$out/sync" receipt-b-c all reverse >/dev/null
fi

{
    printf 'placement\tpeer\tphase\tresult\n'
    if [ "$placement" = local-only ]; then
        printf 'local-only\tA\tproducer-evaluation\t%s\n' "$(eval_status "$A" root-base def-main "$ridA")"
        printf 'local-only\tB\tbefore-local-validation\t%s\n' "$(eval_status "$B" root-base def-main "$ridB")"
        sh "$kernel" validate-definition "$B" root-base def-main "$ridB" local-only B >/dev/null
        printf 'local-only\tB\tafter-local-validation\t%s\n' "$(eval_status "$B" root-base def-main "$ridB")"
        printf 'local-only\tC\tbefore-local-validation\t%s\n' "$(eval_status "$C" root-base def-main "$ridC")"
        sh "$kernel" validate-definition "$C" root-base def-main "$ridC" local-only C >/dev/null
        printf 'local-only\tC\tafter-local-validation\t%s\n' "$(eval_status "$C" root-base def-main "$ridC")"
    else
        printf 'synchronized\tA\tafter-sync\t%s\n' "$(eval_status "$A" root-base def-main "$ridA")"
        printf 'synchronized\tB\tafter-sync\t%s\n' "$(eval_status "$B" root-base def-main "$ridB")"
        printf 'synchronized\tC\tafter-sync\t%s\n' "$(eval_status "$C" root-base def-main "$ridC")"
    fi
    sh "$kernel" export "$C" >"$out/state/c-before-capability.tsv"
    sh "$kernel" add-capability "$C" typed-compare
    sh "$kernel" export "$C" >"$out/state/c-after-capability.tsv"
    cmp "$out/state/c-before-capability.tsv" "$out/state/c-after-capability.tsv"
    printf '%s\tC\tafter-local-capability\t%s\n' "$placement" "$(eval_status "$C" root-base def-main "$ridC")"
} >"$out/reports/eligibility.tsv"

evalA=$(sh "$kernel" evaluate "$A" root-base def-main "$ridA")
sh "$kernel" export "$A" >"$out/state/source.tsv"
{
    printf 'metric\tvalue\n'
    awk -F '\t' '$2=="association"&&$3=="entity-lef"&&$4=="display-name"{n++}END{print "semantic-associations\t"n+0}' "$out/state/source.tsv"
    printf '%s\n' "$evalA" | awk -F '\t' '{print "source-occurrences\t"$4}'
    awk -F '\t' '$2=="association"&&$3=="entity-lef"&&$4=="display-name"{n=split($6,a,/,/);links+=n}END{print "provenance-links\t"links+0}' "$out/state/source.tsv"
    printf '%s\n' "$evalA" | awk -F '\t' '{print "secret-leaks\t"$5}'
} >"$out/reports/source-provenance.tsv"

snapshot() {
    _phase=$1 _peer=$2
    _results=$(awk 'END{print (NR>0 ? NR-1 : 0)}' "$_peer/local/results.tsv")
    sh "$kernel" export "$_peer" >"$out/state/snapshot.tsv"
    _transitions=$(awk -F '\t' '$2=="state_transition"{n++}END{print n+0}' "$out/state/snapshot.tsv")
    _observations=$(awk -F '\t' '$2=="decision_observation"{n++}END{print n+0}' "$out/state/snapshot.tsv")
    _roots=$(awk -F '\t' '$2=="root"&&$1~/^root-(left|right|merge)$/{n++}END{print n+0}' "$out/state/snapshot.tsv")
    _publications=$(awk -F '\t' '$2=="publication"&&$1!="publication-base"{n++}END{print n+0}' "$out/state/snapshot.tsv")
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$_phase" "$_results" "$_transitions" "$_observations" "$_roots" "$_publications"
}

snapshot ordinary-evaluation "$B" >"$out/state/effect-ordinary.row"
record_fixture_result "$B" result-left
snapshot record-result "$B" >"$out/state/effect-record.row"
sh "$kernel" export "$B" >"$out/state/left.before.tsv"
if sh "$kernel" apply-effect "$B" effect-left before-ingest >"$out/state/fail.out" 2>"$out/state/fail.err"; then
    printf 'CORE_V1_FAILPOINT_ACCEPTED\n' >&2; exit 1
fi
snapshot failed-effect "$B" >"$out/state/effect-failed.row"
sh "$kernel" apply-effect "$B" effect-left none >/dev/null
sh "$kernel" export "$B" >"$out/state/left.after.tsv"
snapshot accepted-effect "$B" >"$out/state/effect-accepted.row"
sh "$kernel" publish-root "$B" root-left accepted
snapshot published-effect "$B" >"$out/state/effect-published.row"
sh "$kernel" apply-effect "$B" effect-left none >/dev/null
snapshot duplicate-effect "$B" >"$out/state/effect-duplicate.row"
{
    printf 'phase\tresult_store\ttransitions\tobservations\tnew_roots\tpublications\n'
    cat "$out/state/effect-ordinary.row" "$out/state/effect-record.row" "$out/state/effect-accepted.row" \
        "$out/state/effect-published.row" "$out/state/effect-duplicate.row" "$out/state/effect-failed.row"
} >"$out/reports/effect-boundary.tsv"

record_fixture_result "$C" result-right
sh "$kernel" export "$C" >"$out/state/right.before.tsv"
sh "$kernel" apply-effect "$C" effect-right none >/dev/null
sh "$kernel" export "$C" >"$out/state/right.after.tsv"
sh "$kernel" publish-root "$C" root-right accepted
sh "$kernel" sync "$B" "$A" "$out/sync" fork-left all normal >/dev/null
sh "$kernel" sync "$C" "$A" "$out/sync" fork-right all reverse >/dev/null

heads_csv() { sh "$kernel" derive-headset "$1" | paste -sd, -; }
fork_heads=$(heads_csv "$A")
[ "$fork_heads" = root-left,root-right ] || { printf 'CORE_V1_FORK_HEADSET: %s\n' "$fork_heads" >&2; exit 1; }
left_language=$(sh "$kernel" evaluate "$A" root-left def-main "$ridA" | awk -F '\t' '$1=="eligible"{print $3}')
right_language=$(sh "$kernel" evaluate "$A" root-right def-main "$ridA" | awk -F '\t' '$1=="eligible"{print $3}')
[ -n "$left_language" ] && [ -n "$right_language" ] || { printf 'CORE_V1_MULTI_HEAD_RESULT_MISSING\n' >&2; exit 1; }
conflict_predicate=$(awk -F '\t' 'NR==2{print $2}' "$root/fixtures/merge-choice.tsv")
[ "$conflict_predicate" = preferred-language ] && [ "$left_language" != "$right_language" ] || { printf 'CORE_V1_MULTI_HEAD_CONFLICT_MISSING\n' >&2; exit 1; }
fork_conflict=PREFERRED_LANGUAGE_CONFLICT

merge_receipt=receipt-merge-A
[ "$placement" = synchronized ] && merge_receipt=receipt-merge
sh "$kernel" validate-definition "$A" root-left def-merge "$merge_receipt" "$placement" A >/dev/null
merge_choice=$(awk -F '\t' 'NR==2{print $3}' "$root/fixtures/merge-choice.tsv")
merge_predicate=$(awk -F '\t' 'NR==2{print $2}' "$root/fixtures/merge-choice.tsv")
sh "$kernel" export "$A" >"$out/state/pre-merge.tsv"
if [ "$control" = wrong-merge-choice ]; then merge_choice=assoc-language-en; fi
merge_language=$(awk -F '\t' -v id="$merge_choice" -v predicate="$merge_predicate" '$1==id&&$2=="association"&&$4==predicate{print $5;found=1}END{if(!found)exit 1}' "$out/state/pre-merge.tsv")
merge_display=$(sh "$kernel" evaluate "$A" root-left def-main "$ridA" | awk -F '\t' '$1=="eligible"{print $2}')
sh "$kernel" record-result "$A" result-merge root-left,root-right def-merge "$merge_display" "$merge_language" complete
if [ "$control" != wrong-merge-choice ]; then
    awk -F '\t' -v choice="$merge_choice" -v display="$merge_display" -v language="$merge_language" '$1=="result-merge"&&$5==choice&&$6==display&&$7==language&&$8=="complete"{ok=1}END{exit !ok}' "$root/fixtures/results.tsv"
fi
sh "$kernel" export "$A" >"$out/state/merge.before.tsv"
sh "$kernel" apply-effect "$A" effect-merge none >/dev/null
sh "$kernel" export "$A" >"$out/state/merge.after.tsv"
stored_heads=$(heads_csv "$A")
sh "$kernel" publish-root "$A" root-merge rejected
rejected_heads=$(heads_csv "$A")
sh "$kernel" publish-root "$A" root-merge accepted
merged_heads=$(heads_csv "$A")
{
    printf 'phase\thead_count\theads\tconflict\n'
    printf 'base\t1\troot-base\tnone\n'
    printf 'offline-merged-inventory\t2\t%s\t%s\n' "$fork_heads" "$fork_conflict"
    printf 'stored-merge-unpublished\t2\t%s\t%s\n' "$stored_heads" "$fork_conflict"
    printf 'rejected-merge-publication\t2\t%s\t%s\n' "$rejected_heads" "$fork_conflict"
    printf 'explicit-merge\t1\t%s\tnone\n' "$merged_heads"
} >"$out/reports/headsets.tsv"

sh "$kernel" export "$A" >"$out/state/causal.tsv"
printf '' >"$out/state/causal.rows"
sed -n '2,$p' "$root/fixtures/effects.tsv" | while IFS='	' read -r effect _bases association _predicate _value result transition observation newroot; do
    transition_row=$(awk -F '\t' -v id="$transition" '$1==id{print}' "$out/state/causal.tsv")
    observation_row=$(awk -F '\t' -v id="$observation" '$1==id{print}' "$out/state/causal.tsv")
    root_row=$(awk -F '\t' -v id="$newroot" '$1==id{print}' "$out/state/causal.tsv")
    publication=$(awk -F '\t' -v root="$newroot" '$2=="publication"&&$5==root&&$6=="accepted"{print $1}' "$out/state/causal.tsv")
    transition_result=$(printf '%s\n' "$transition_row" | awk -F '\t' '{print $5}')
    observation_result=$(printf '%s\n' "$observation_row" | awk -F '\t' '{print $5}')
    printf '%s\n' "$transition_row" | awk -F '\t' -v e="$effect" -v result="$result" -v root="$newroot" '$3==e&&$5==result&&$7==root{ok=1}END{exit !ok}'
    if [ "$control" != wrong-causal-link ] || [ "$effect" != effect-merge ]; then
        printf '%s\n' "$observation_row" | awk -F '\t' -v e="$effect" -v result="$result" -v transition="$transition" -v root="$newroot" '$3==e&&$5==result&&$6==transition&&$7==root{ok=1}END{exit !ok}'
    fi
    printf '%s\n' "$root_row" | awk -F '\t' -v e="$effect" '$6==e{ok=1}END{exit !ok}'
    case $effect in effect-left) producer=$B;; effect-right) producer=$C;; *) producer=$A;; esac
    awk -F '\t' -v id="$transition_result" '$1==id&&$6=="complete"{ok=1}END{exit !ok}' "$producer/local/results.tsv"
    choice=-; [ "$effect" != effect-merge ] || choice=$merge_choice
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$effect" "$choice" "$observation_result" "$association" "$transition" "$observation" "$newroot" "$publication"
done >"$out/state/causal.rows"
{
    printf 'effect\tmerge_choice\tresult\tassociation\ttransition\tobservation\troot\tpublication\n'
    LC_ALL=C sort "$out/state/causal.rows"
} >"$out/reports/causal-path.tsv"

{
    printf 'case_id\tassociation\ttransition\tobservation\troot\n'
    for name in left merge right; do
        comm -13 "$out/state/$name.before.tsv" "$out/state/$name.after.tsv" | awk -F '\t' -v case_id="accepted-$name" 'BEGIN{OFS="\t"}$2=="association"{a=$1}$2=="state_transition"{t=$1}$2=="decision_observation"{o=$1}$2=="root"{r=$1}END{if(!(a&&t&&o&&r))exit 1;print case_id,a,t,o,r}'
    done
    sed -n '2,$p' "$root/fixtures/effect-negative-cases.tsv" | awk -F '\t' 'BEGIN{OFS="\t"}{print $1,"-","-","-","-"}'
} | { IFS= read -r header; printf '%s\n' "$header"; LC_ALL=C sort; } >"$out/reports/effect-object-deltas.tsv"

sh "$kernel" sync "$A" "$B" "$out/sync" merge-a-b all normal >/dev/null
sh "$kernel" sync "$A" "$C" "$out/sync" merge-prefix 1 normal >"$out/state/prefix-status.tsv"
grep '^incomplete' "$out/state/prefix-status.tsv" >/dev/null
sh "$kernel" sync-resume "$out/sync/session-merge-prefix" "$C" all normal >"$out/state/resume-status.tsv"
grep '^complete' "$out/state/resume-status.tsv" >/dev/null
sh "$kernel" sync "$A" "$C" "$out/sync" merge-replay all reverse >"$out/state/replay-status.tsv"

replay_receipt=$ridA
sh "$kernel" export "$A" >"$out/state/persisted-repository.tsv"
reopened="$out/state/reopened"
sh "$kernel" init "$reopened" sqlite "$root/fixtures/local-a.tsv"
sh "$kernel" put-object "$reopened" "$out/state/persisted-repository.tsv"
if [ "$placement" = local-only ]; then
    sh "$kernel" validate-definition "$reopened" root-base def-main "$replay_receipt" local-only A >/dev/null
fi
[ "$(awk 'END{print NR+0}' "$reopened/local/prepared.tsv")" -eq 1 ] || { printf 'CORE_V1_PREPARED_CACHE_NOT_EMPTY\n' >&2; exit 1; }
{
    printf 'root\tselected_display\tselected_language\tprovenance_occurrences\tstatus\n'
    for r in root-base root-left root-merge root-right; do
        sh "$kernel" evaluate "$reopened" "$r" def-main "$replay_receipt" | awk -F '\t' -v root="$r" 'BEGIN{OFS="\t"}$1=="eligible"{print root,$2,$3,$4,"complete"}'
    done
} | { IFS= read -r header; printf '%s\n' "$header"; LC_ALL=C sort; } >"$out/reports/replay.tsv"

for p in "$A" "$B" "$C"; do sh "$kernel" export "$p" >"$out/state/$(basename "$p").final.tsv"; done
cmp "$out/state/A.final.tsv" "$out/state/B.final.tsv"
cmp "$out/state/A.final.tsv" "$out/state/C.final.tsv"
if grep -E 'accepted_binding|executor_capability|prepared_id|session' "$out/state/A.final.tsv"; then
    printf 'CORE_V1_LOCAL_EXPORT_LEAK\n' >&2; exit 1
fi
printf 'CORE_V1_SCENARIO_VALID\t%s\n' "$placement"
