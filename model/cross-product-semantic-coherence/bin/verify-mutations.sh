#!/bin/sh
# shellcheck shell=sh
# size-exception: sixteen positive-precondition and actual-artifact detectors stay visibly paired
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: kill all sixteen E169 decision-site mutations from actual artifacts
# Globals: TMPDIR may select private temporary storage
# Arguments: none
# Outputs: one frozen marker relation and E169_MUTATIONS_VALID
# Returns: zero only after every positive precondition and illegal artifact is observed
# State Effects: creates and removes a private temporary work root
# Idempotency: accepted fixtures produce the same sixteen markers
set -eu

[ "$#" -eq 0 ] || { printf 'E169_MUTATIONS_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e169-mutations.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

sh "$bin_dir/evaluate-posix.sh" "$work/normal" >/dev/null
manifest=$component/../public-candidate-semantics/VERSION-MANIFEST.tsv
cp "$manifest" "$work/manifest-before"
markers=$work/mutation-markers.tsv
printf 'mutation_id\tfrozen_marker\tartifact_observation\n' >"$markers"

record_marker() {
    mutation_id=$1
    awk -F '\t' -v id="$mutation_id" '
        BEGIN { OFS="\t" }
        NR>1 && $1==id { print $1,$8,"actual-artifact-observed"; n++ }
        END { exit n==1 ? 0 : 1 }
    ' "$component/fixtures/mutations.tsv" >>"$markers"
}

run_mutant() {
    mutation_id=$1
    sh "$bin_dir/evaluate-mutation.sh" "$mutation_id" "$work/normal" "$work/$mutation_id" >/dev/null
}

# MX01: the normal additive relation and proposal exist; the faulty set
# derivation actually hides that witness and emits unchanged.
awk -F '\t' 'NR>1 && $8=="relation-selection-witness-002" {n++} END{exit n==1?0:1}' \
    "$work/normal/candidate-differences.tsv"
awk -F '\t' 'NR>1 && $8=="additive" && $4==1 {n++} END{exit n==1?0:1}' \
    "$work/normal/classification-proposals.tsv"
run_mutant MX01
awk -F '\t' 'NR>1 && $3=="relation-selection-witness-002" && $4=="-" && $5=="unchanged" {n++} END{exit n==1?0:1}' \
    "$work/MX01/difference-report.tsv"
record_marker MX01

# MX02: no decision requires a human; the mutant publishes a disposable frozen
# authority object and eligibility without touching the actual manifest.
awk -F '\t' 'NR>1 && $3=="HUMAN_VERSION_DECISION_REQUIRED" && $2=="rejected" {n++} END{exit n==1?0:1}' \
    "$work/normal/authority-decisions.tsv"
run_mutant MX02
awk -F '\t' 'NR==2 && $2=="synthetic-human-authority" && $3=="synthetic-frozen" {n++} END{exit n==1?0:1}' \
    "$work/MX02/authority-state.tsv"
awk -F '\t' 'NR==2 && $1=="eligible" && $2=="SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE" {n++} END{exit n==1?0:1}' \
    "$work/MX02/eligibility.tsv"
record_marker MX02

# MX03: normal rejects an undeclared tuple; the mutant accepts while its
# requested and declared immutable Object refs visibly differ.
awk -F '\t' 'NR>1 && $3=="SYNTHETIC_VERSION_OBJECT_DECISION_REQUIRED" && $2=="rejected" {n++} END{exit n>=1?0:1}' \
    "$work/normal/authority-decisions.tsv"
run_mutant MX03
awk -F '\t' 'NR>1 && $3!=$4 && $5=="eligible" {n++} END{exit n>=1?0:1}' "$work/MX03/eligibility.tsv"
record_marker MX03

# MX04: normal preserves distinct Head pins.  The mutant resolves the A Head
# through ambient B Semantics and its actual Result bytes gain B's witness.
awk -F '\t' 'NR>1 && $1=="HEAD01" && $6=="semantics-001-a" {a++} NR>1 && $1=="HEAD02" && $6=="semantics-002-a" {b++} END{exit a==1&&b==1?0:1}' \
    "$work/normal/head-results.tsv"
run_mutant MX04
awk -F '\t' 'NR>1 && $2=="semantics-001-a" && $3=="semantics-002-a" && $5 ~ /semantics-witness=value-soc-witness/ {n++} END{exit n==1?0:1}' \
    "$work/MX04/head-results.tsv"
record_marker MX04

# MX05: B normally consumes its generated B Receipt.  The mutant's actual
# store contains both Prepared and Result authorized by an A Receipt.
awk -F '\t' 'NR>1 && $6=="semantics-002-a" && $8 ~ /receipt-generated-b-/ {n++} END{exit n==2?0:1}' \
    "$work/normal/head-results.tsv"
run_mutant MX05
awk -F '\t' 'NR>1 && $4=="semantics-002-a" && $6=="semantics-001-a" {kind[$1]=1;n++} END{exit n==2&&kind["Prepared"]&&kind["Result"]?0:1}' \
    "$work/MX05/artifact-store.tsv"
record_marker MX05

# MX06: normal inventory retains three Results beside one typed unsupported
# status.  The faulty accumulator's actual inventory contains no Result.
awk -F '\t' 'NR>1 && $2=="result" {r++} NR>1 && $2=="status" && $4=="UNSUPPORTED_SEMANTICS" {s++} END{exit r==3&&s==1?0:1}' \
    "$work/normal/head-results.tsv"
run_mutant MX06
awk -F '\t' 'NR>1 && $2=="result" {r++} NR>1 && $2=="status" && $4=="UNSUPPORTED_SEMANTICS" {s++} END{exit r==0&&s==1?0:1}' \
    "$work/MX06/head-results.tsv"
record_marker MX06

# MX07: a normal invalid Definition publishes neither Receipt nor Prepared.
# The faulty Stored-only gate publishes an actual Prepared artifact.
awk -F '\t' 'NR>1 && $13!="accepted" && $17==0 && $19=="-" {n++} END{exit n>=1?0:1}' \
    "$work/normal/validation-results.tsv"
run_mutant MX07
awk -F '\t' 'NR>1 && $1=="Prepared" && $4!="accepted" && $5=="-" {n++} END{exit n==1?0:1}' \
    "$work/MX07/artifact-store.tsv"
record_marker MX07

# MX08: ordinary valid Definition data needs no privileged level.  The faulty
# validator rejects that actual graph for a missing Meta class.
awk -F '\t' 'NR>1 && $13=="accepted" && !accepted[$2 SUBSEP $3]++ {n++} END{exit n>0?0:1}' "$work/normal/validation-results.tsv"
run_mutant MX08
awk -F '\t' -v normal="$work/normal/validation-results.tsv" '
    FILENAME==normal {if(FNR>1&&$13=="accepted") accepted[$2 SUBSEP $3]=1;next}
    FNR>1&&accepted[$1 SUBSEP $2]&&$3=="ordinary"&&$4=="PRIVILEGED_META_REQUIRED"&&$5==0{n++}
    END{exit n==1?0:1}' "$work/normal/validation-results.tsv" "$work/MX08/validation-results.tsv"
record_marker MX08

# MX09: changed Definition bytes normally reject the old Receipt.  The faulty
# reference-only binding publishes a Result with visibly unequal bytes.
awk -F '\t' 'NR>1 && $13=="DEFINITION_OBJECT_MISMATCH" && $18==0 {n++} END{exit n==1?0:1}' \
    "$work/normal/validation-results.tsv"
run_mutant MX09
awk -F '\t' 'NR>1 && $1=="Result" && $5!=$6 {n++} END{exit n==1?0:1}' "$work/MX09/artifact-store.tsv"
record_marker MX09

# MX10: every normal identity row is local to its Head/Context.  The faulty
# Entity-only projection imports at least one foreign Head relation.
awk -F '\t' 'NR>1 && $3=="identity" && (($1=="HEAD01"&&$2!="ctx-employee")||($1=="HEAD02"&&$2!="ctx-father")||($1=="HEAD03"&&$2!="ctx-soc")){bad++} END{exit bad==0?0:1}' \
    "$work/normal/context-delegation-views.tsv"
run_mutant MX10
awk -F '\t' 'NR>1 && $1!=$5 && $2!=$6 {n++} END{exit n>=1?0:1}' "$work/MX10/context-view.tsv"
record_marker MX10

# MX11: normal father retraction is local while active siblings remain active.
# The faulty global scope suppresses at least one active foreign delegation.
awk -F '\t' 'NR>1 && $3=="delegation" && $7=="active" {a++} NR>1 && $3=="delegation-status" && $7=="retracted" {r++} END{exit a==2&&r==1?0:1}' \
    "$work/normal/context-delegation-views.tsv"
run_mutant MX11
awk -F '\t' 'NR>1 && $3=="active" && $4=="suppressed-by-foreign-retraction" {n++} END{exit n>=1?0:1}' \
    "$work/MX11/delegation-views.tsv"
record_marker MX11

# MX12: normal parent and merge Results are separate immutable bytes.  The
# mutant's actual store rewrites one parent to the distinct merge bytes.
awk -F '\t' 'NR>1 && $2=="parent" {p++} NR>1 && $2=="merge" {m++} END{exit p==4&&m==1?0:1}' \
    "$work/normal/identity-results.tsv"
run_mutant MX12
awk -F '\t' -v before="$work/MX12/result-store.before.tsv" -v publication="$work/MX12/publication.tsv" '
    FILENAME==before {if(FNR>1){role[$1]=$2;old[$1]=$3};next}
    FILENAME==publication {if(FNR>1&&$1=="merge-result"&&$3=="parent-overwritten") target=$2;next}
    FNR>1 {if($1==target&&role[$1]=="parent"&&old[$1]!=$3)n++}
    END{exit n==1?0:1}' "$work/MX12/result-store.before.tsv" "$work/MX12/publication.tsv" "$work/MX12/result-store.after.tsv"
record_marker MX12

# MX13: missing historical input normally fails without changing Current.  The
# faulty resolver records Current itself as the input source.
awk -F '\t' 'NR>1 && $3=="HISTORICAL_INPUT_MISSING" && $7=="unchanged" {n++} END{exit n==1?0:1}' \
    "$work/normal/archive-replay.tsv"
run_mutant MX13
cmp "$work/MX13/current-store.before.tsv" "$work/MX13/current-store.after.tsv"
awk -F '\t' -v archive="$work/MX13/archive-store.tsv" -v current="$work/MX13/current-store.after.tsv" '
    FILENAME==archive {if(FNR>1) archived[$1]=1;next}
    FILENAME==current {if(FNR>1){current_object[$1]=$2;current_bytes[$1]=$5};next}
    FNR>1&& !archived[$2] && current_object[$3]==$2 && current_bytes[$3]!="" &&
      $4=="context=ctx-soc;semantics-witness=value-soc-witness;soc-role=incident-commander" &&
      $5=="CURRENT_SUBSTITUTED"&&$6=="unchanged"{n++}
    END{exit n==1?0:1}' "$work/MX13/archive-store.tsv" "$work/MX13/current-store.after.tsv" "$work/MX13/archive-replay.tsv"
record_marker MX13

# MX14-MX16: each normal control traverses the shared publication predicate and
# produces no artifact.  Omitting exactly that predicate makes both independent
# executors publish actual Prepared and Result rows for only the targeted case.
for mx in MX14 MX15 MX16
do
    case $mx in
        MX14) target=HC01-unpinned ;;
        MX15) target=HC02-receipt-closure ;;
        MX16) target=HC03-context-audience ;;
    esac
    awk -F '\t' -v id="$target" 'NR>1&&$1==id&&$3==0&&$4==0{n++}END{exit n==1?0:1}' \
        "$work/normal/head-consumption-controls.tsv"
    [ "$(wc -l <"$work/normal/head-control-artifacts.tsv" | tr -d ' ')" -eq 1 ]
    run_mutant "$mx"
    for backend in posix sqlite; do
        awk -F '\t' -v id="$target" 'NR>1&&$1==id&&$2=="VALID_RESULT"&&$3==1&&$4==1{n++}END{exit n==1?0:1}' \
            "$work/$mx/$backend/head-consumption-controls.tsv"
        awk -F '\t' -v id="$target" '
            NR>1 {
                rows++
                if($1==id && $2=="Prepared") prepared++
                if($1==id && $2=="Result") result++
            }
            END { exit rows==2 && prepared==1 && result==1 ? 0 : 1 }
        ' "$work/$mx/$backend/head-control-artifacts.tsv"
    done
    cmp "$work/$mx/posix/head-consumption-controls.tsv" "$work/$mx/sqlite/head-consumption-controls.tsv"
    cmp "$work/$mx/posix/head-control-artifacts.tsv" "$work/$mx/sqlite/head-control-artifacts.tsv"
    record_marker "$mx"
done

cmp -s "$work/manifest-before" "$manifest" || {
    printf 'E169_VERSION_MANIFEST_CHANGED\n' >&2
    exit 1
}
sed -n '2,$p' "$markers" | LC_ALL=C sort -k1,1 >"$work/markers.sorted"
{
    sed -n '1p' "$markers"
    sed -n 'p' "$work/markers.sorted"
} >"$work/markers.final"
sh "$bin_dir/assert.sh" "$component/expected/mutation-markers.tsv" "$work/markers.final"
printf 'E169_MUTATIONS_VALID mutations=16\n'
