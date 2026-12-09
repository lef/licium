#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: prove normal preconditions and kill all eleven frozen decision mutations from actual reports
# Globals: none
# Arguments: none
# Outputs: exact E164 mutation marker relation and E164_MUTATIONS_VALID
# Returns: zero only when each normal witness exists and each mutated illegal observation is reached
# State Effects: creates and removes a fresh temporary directory
# Idempotency: repeated runs inspect the same fixture-derived observations
set -eu

[ "$#" -eq 0 ] || { printf 'E164_MUTATION_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e164.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
tab=$(printf '\t')

sh "$bin_dir/evaluate-posix.sh" "$work/normal"
sh "$bin_dir/evaluate-list.sh" "$work/list-normal"
sh "$bin_dir/evaluate-sqlite.sh" "$work/sqlite-normal"
sh "$bin_dir/evaluate-portability.sh" "$work/normal" "$work/sqlite-normal" "$work/portable-normal.tsv"
LICIUM_ARCHIVE_EVIDENCE_DIR="$work/archive-normal-evidence" \
    sh "$bin_dir/verify-archive.sh" "$work/archive-normal.tsv" >/dev/null

# Normal positive preconditions are exact report observations. A mutation is
# never credited merely because its process ran or returned nonzero.
grep -Fxq "ctx-soc${tab}lef${tab}soc-role${tab}incident-commander${tab}prov-soc" "$work/normal/e159-identities.tsv"
grep -Fxq "agent-valid${tab}accepted${tab}-${tab}d-agent${tab}agent-soc-1${tab}lef${tab}prov-agent" "$work/normal/e160-delegation-results.tsv"
grep -Fxq "agent-retracted${tab}rejected${tab}DELEGATION_RETRACTED${tab}d-retracted${tab}-${tab}-${tab}-" "$work/normal/e160-delegation-results.tsv"
grep -Fxq "corp${tab}lef${tab}display-name${tab}Lef${tab}prov-corp-name" "$work/normal/e160-domain-selection.tsv"
grep -Fxq "V01-valid${tab}eligible${tab}ELIGIBLE${tab}semantics-001-a${tab}definition-main-001${tab}receipt-main-001${tab}semantics-001-a${tab}semantics-bytes-001-a" "$work/normal/e156-version-binding.tsv"
grep -Fxq "V05-wrong-receipt${tab}rejected${tab}RECEIPT_REFERENCE_MISMATCH${tab}-${tab}-${tab}-${tab}semantics-001-a${tab}semantics-bytes-001-a" "$work/normal/e156-version-binding.tsv"
grep -Fxq "flat-to-sqlite${tab}byte-identical${tab}byte-identical${tab}byte-identical${tab}1${tab}portable-equal" "$work/portable-normal.tsv"
grep -Fxq "before-merge${tab}2${tab}root-left,root-right${tab}0${tab}0" "$work/normal/e162-headsets.tsv"
grep -Fxq "complete-detached-restore${tab}replayed${tab}byte-identical${tab}byte-identical${tab}byte-identical${tab}byte-identical${tab}root-current${tab}root-current" "$work/archive-normal.tsv"
grep -Fxq "missing-historical-input${tab}rejected${tab}HISTORICAL_INPUT_MISSING${tab}-${tab}-${tab}-${tab}root-current${tab}root-current" "$work/archive-normal.tsv"
grep -Fxq "current${tab}root-current" "$work/archive-normal-evidence/state.tsv"
grep -Fxq "headset${tab}root-current" "$work/archive-normal-evidence/state.tsv"
grep -Fxq "restore${tab}no-publication${tab}-" "$work/archive-normal-evidence/publication.tsv"
grep -Fxq "missing-historical-input${tab}typed-failure${tab}-${tab}not-evaluated${tab}0" "$work/archive-normal-evidence/historical-resolution.tsv"
[ ! -e "$work/archive-normal-evidence/substituted-view.tsv" ]
awk -F '\t' '$1=="e157-08" && $3=="sequence-graph" && $6==1 && $7==1 {ok=1} END{exit !ok}' "$work/list-normal/e157-representation-matrix.tsv"
awk -F '\t' '$1=="e157-08" {occ++; provenance[$3]=1} END{for (p in provenance) pc++; exit !(occ==2 && pc==2)}' \
    "$work/list-normal/e157-sequence-graph-projection.tsv"

markers=$work/markers.tsv
printf 'mutation_id\tmarker\tillegal_observation\n' >"$markers"

run_posix_mutation() {
    _id=$1
    LICIUM_MUTATION="$_id" sh "$bin_dir/evaluate-posix.sh" "$work/$_id" >/dev/null
}

run_posix_mutation MV01
grep -Fxq "ctx-soc${tab}lef${tab}private-note${tab}SECRET-E159${tab}prov-secret" "$work/MV01/e159-identities.tsv"
printf 'MV01\tE164_MV01_KILLED\tctx-soc/private-note/SECRET-E159\n' >>"$markers"

run_posix_mutation MV02
grep -Fxq "agent-scope-mismatch${tab}accepted${tab}-${tab}d-agent${tab}agent-soc-1${tab}lef${tab}prov-agent" "$work/MV02/e160-delegation-results.tsv"
printf 'MV02\tE164_MV02_KILLED\td-agent/included-with-scope-admin\n' >>"$markers"

run_posix_mutation MV03
grep -Fxq "agent-retracted${tab}accepted${tab}-${tab}d-retracted${tab}agent-retracted${tab}lef${tab}prov-retracted" "$work/MV03/e160-delegation-results.tsv"
printf 'MV03\tE164_MV03_KILLED\td-retracted/included\n' >>"$markers"

run_posix_mutation MV04
grep -Fxq "external${tab}lef${tab}display-name${tab}Lef${tab}prov-external-name" "$work/MV04/e160-domain-selection.tsv"
printf 'MV04\tE164_MV04_KILLED\tprov-external-name/exported\n' >>"$markers"

run_posix_mutation MV05
awk -F '\t' '$1=="V02-ambient-latest" && $2=="eligible" && $3=="ELIGIBLE" && $4=="semantics-002-a" {ok=1} END{exit !ok}' "$work/MV05/e156-version-binding.tsv"
printf 'MV05\tE164_MV05_KILLED\tambient-semantics-0.0.2/accepted\n' >>"$markers"

run_posix_mutation MV06
awk -F '\t' '$1=="V05-wrong-receipt" && $2=="eligible" && $6=="receipt-other-001" {ok=1} END{exit !ok}' "$work/MV06/e156-version-binding.tsv"
printf 'MV06\tE164_MV06_KILLED\treceipt-other-001/reused-for-definition-main-001\n' >>"$markers"

LICIUM_MUTATION=MV07 sh "$bin_dir/evaluate-portability.sh" "$work/normal" "$work/sqlite-normal" "$work/MV07.tsv"
grep -Fxq "flat-to-sqlite${tab}portable-drift${tab}byte-identical${tab}portable-drift${tab}1${tab}portable-drift" "$work/MV07.tsv"
printf 'MV07\tE164_MV07_KILLED\tflat-to-sqlite/portable-drift\n' >>"$markers"

run_posix_mutation MV08
grep -Fxq "before-merge${tab}1${tab}root-left${tab}0${tab}0" "$work/MV08/e162-headsets.tsv"
printf 'MV08\tE164_MV08_KILLED\tbefore-merge/cardinality-1\n' >>"$markers"

LICIUM_MUTATION=MV09 LICIUM_ARCHIVE_EVIDENCE_DIR="$work/MV09-evidence" \
    sh "$bin_dir/verify-archive.sh" "$work/MV09.tsv" >/dev/null
grep -Fxq "current${tab}root-merge" "$work/MV09-evidence/state.tsv"
grep -Fxq "headset${tab}root-merge" "$work/MV09-evidence/state.tsv"
grep -Fxq "restore${tab}implicit-publication${tab}root-merge" "$work/MV09-evidence/publication.tsv"
awk -F '\t' '$1=="complete-detached-restore" && $7=="root-merge" {ok=1} END{exit !ok}' "$work/MV09.tsv"
printf 'MV09\tE164_MV09_KILLED\tcurrent/root-merge\n' >>"$markers"

LICIUM_MUTATION=MV10 LICIUM_ARCHIVE_EVIDENCE_DIR="$work/MV10-evidence" \
    sh "$bin_dir/verify-archive.sh" "$work/MV10.tsv" >/dev/null
grep -Fxq "current${tab}root-current" "$work/MV10-evidence/state.tsv"
grep -Fxq "restore${tab}no-publication${tab}-" "$work/MV10-evidence/publication.tsv"
grep -Eq "^missing-historical-input${tab}current-substitution${tab}root-current${tab}evaluated${tab}[1-9][0-9]*$" \
    "$work/MV10-evidence/historical-resolution.tsv"
grep -Fxq "ctx-soc${tab}lef${tab}soc-role${tab}incident-commander${tab}prov-soc" \
    "$work/MV10-evidence/substituted-view.tsv"
grep -Fxq "ctx-soc-valid${tab}accepted${tab}-${tab}1${tab}0" \
    "$work/MV10-evidence/substituted-status.tsv"
awk -F '\t' '$1=="missing-historical-input" && $3=="current-substitution" {ok=1} END{exit !ok}' "$work/MV10.tsv"
printf 'MV10\tE164_MV10_KILLED\tmissing-root/current-substitution\n' >>"$markers"

LICIUM_MUTATION=MV11 sh "$bin_dir/evaluate-list.sh" "$work/MV11" >/dev/null
awk -F '\t' '$1=="e157-08" {occ++; provenance[$3]=1} END{for (p in provenance) pc++; exit !(occ==1 && pc==1)}' \
    "$work/MV11/e157-sequence-graph-projection.tsv"
awk -F '\t' '$1=="e157-08" && $3=="sequence-graph" && $6==0 && $7==0 && $11==0 {ok=1} END{exit !ok}' "$work/MV11/e157-representation-matrix.tsv"
grep -Fxq "e157-list-decision${tab}9${tab}0${tab}0${tab}8${tab}not-adopted${tab}blocked${tab}blocked${tab}sequence-graph-loses-required-occurrence-identity-or-provenance${tab}typed-list-not-automatically-adopted;no-kv-pair-encoding-canonical-encoding-or-distributed-sequence-merge-rule" \
    "$work/MV11/e157-list-decision.tsv"
printf 'MV11\tE164_MV11_KILLED\tduplicate-provenance/occurrences-1\n' >>"$markers"

sh "$bin_dir/assert.sh" "$project_dir/expected/e164-mutation-markers.tsv" "$markers"
printf 'E164_MUTATIONS_VALID mutations=11\n'
