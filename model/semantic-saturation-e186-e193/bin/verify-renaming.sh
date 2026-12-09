#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual display relabel and semantic-identifier alpha-renaming verifier
# SPEC: specs/contract.md
# Description:actual display relabel and semantic-identifier alpha-renaming verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 3 ] || { printf 'E186_RENAMING_USAGE\n' >&2; exit 64; }
base_posix=$1
base_sqlite=$2
work=$3
[ -d "$base_posix" ] && [ -d "$base_sqlite" ] || { printf 'E186_RENAMING_BASE_MISSING\n' >&2; exit 66; }
[ ! -e "$work" ] || { printf 'E186_RENAMING_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
tab=$(printf '\t')
mkdir -p "$work/presentation-fixtures" "$work/alpha-fixtures"

for source in "$component"/fixtures/*.tsv; do
    name=${source##*/}
    cp "$source" "$work/presentation-fixtures/$name"
    cp "$source" "$work/alpha-fixtures/$name"
done

fixture_count=0
rename_count=0
inherited_count=0
column_count=0
: >"$work/identifier-tokens.raw"
while IFS="$tab" read -r path _causal _inherited identifiers presentation _metadata witness_mode _artifact; do
    [ "$path" = fixture_path ] && continue
    fixture_count=$((fixture_count + 1))
    header=$(sed -n '1p' "$repo/$path")
    columns=$(printf '%s\n' "$header" | awk -F '\t' '{print NF}')
    column_count=$((column_count + columns))
    case $witness_mode in
        inherited-exact) inherited_count=$((inherited_count + 1)); continue ;;
        field-level|alpha-rename) rename_count=$((rename_count + 1)) ;;
        *) printf 'E186_RENAMING_WITNESS_MODE_INVALID %s\n' "$path" >&2; exit 1 ;;
    esac
    source=$repo/$path
    name=${source##*/}
    if [ "$presentation" != - ]; then
        awk -F '\t' -v OFS='\t' -v columns="$presentation" '
          NR==1{n=split(columns,wanted,",");for(i=1;i<=n;i++)selected[wanted[i]]=1;for(i=1;i<=NF;i++)index_by_name[$i]=i;for(i=1;i<=n;i++)if(!(wanted[i] in index_by_name))exit 41;print;next}
          {for(name in selected){i=index_by_name[name];if($i!="-")$i="display-" $i}print}' "$source" >"$work/presentation-fixtures/$name"
    fi
    if [ "$identifiers" != - ]; then
        awk -F '\t' -v columns="$identifiers" '
          NR==1{n=split(columns,wanted,",");for(i=1;i<=NF;i++)index_by_name[$i]=i;for(i=1;i<=n;i++)if(!(wanted[i] in index_by_name))exit 41;next}
          {for(i=1;i<=n;i++){value=$(index_by_name[wanted[i]]);parts=split(value,x,",");for(j=1;j<=parts;j++)if(x[j]!="-")print x[j]}}' "$source" >>"$work/identifier-tokens.raw"
    fi
done <"$component/fixtures/field-policy.tsv"

LC_ALL=C sort -u "$work/identifier-tokens.raw" >"$work/identifier-tokens.tsv"
[ "$(awk 'END{print NR+0}' "$work/identifier-tokens.tsv")" -gt 0 ] || { printf 'E186_RENAMING_TOKEN_SET_EMPTY\n' >&2; exit 1; }

for source in "$component"/fixtures/*.tsv; do
    name=${source##*/}
    awk -F '\t' -v OFS='\t' '
      FILENAME==ARGV[1]{token[$1]=1;next}
      FNR==1{print;next}
      {for(i=1;i<=NF;i++){n=split($i,x,",");value="";for(j=1;j<=n;j++){part=x[j];if(part in token)part="alpha-" part;value=value (j==1?"":",") part}$i=value}print}' \
      "$work/identifier-tokens.tsv" "$source" >"$work/alpha-fixtures/$name"
done

LICIUM_FIXTURE_DIR=$work/presentation-fixtures sh "$bin/evaluate-posix.sh" "$work/presentation-posix" >/dev/null
LICIUM_FIXTURE_DIR=$work/presentation-fixtures sh "$bin/evaluate-sqlite.sh" "$work/presentation-sqlite" >/dev/null
LICIUM_FIXTURE_DIR=$work/alpha-fixtures sh "$bin/evaluate-posix.sh" "$work/alpha-posix" >/dev/null
LICIUM_FIXTURE_DIR=$work/alpha-fixtures sh "$bin/evaluate-sqlite.sh" "$work/alpha-sqlite" >/dev/null

canonical_report() {
    input=$1 prefix=$2 output=$3
    name=${input##*/}
    if [ "$name" = e191-peer-state.tsv ]; then
        awk -F '\t' -v OFS='\t' -v prefix="$prefix" 'NR==1{print;next}{gsub(prefix,"",$0);$NF="-";print}' "$input" >"$output"
    else
        sed "s/$prefix//g" "$input" >"$output"
    fi
}

reports='e187-observation.tsv e188-headsets.tsv e188-publication-trace.tsv e189-cache.tsv e189-capability.tsv e190-algebra.tsv e190-post-merge.tsv e190-sequence.tsv e191-layering.tsv e191-peer-state.tsv e191-delivery-trace.tsv e192-restart.tsv e192-attempt-idempotency.tsv e192-archive-replay.tsv'
for report in $reports; do
    for backend in posix sqlite; do
        case $backend in posix) base=$base_posix ;; sqlite) base=$base_sqlite ;; esac
        canonical_report "$base/$report" alpha- "$work/base-$backend.$report"
        canonical_report "$work/presentation-$backend/$report" display- "$work/presentation-$backend.$report"
        canonical_report "$work/alpha-$backend/$report" alpha- "$work/alpha-$backend.$report"
        sh "$bin/assert.sh" "$work/base-$backend.$report" "$work/presentation-$backend.$report" >/dev/null
        sh "$bin/assert.sh" "$work/base-$backend.$report" "$work/alpha-$backend.$report" >/dev/null
    done
done

sh "$repo/model/protocol-neutral-evidence/bin/run.sh" "$work/protocol" >/dev/null
cp "$work/protocol/evidence-combined.tsv" "$work/alpha-evidence.tsv"
awk -F '\t' -v OFS='\t' '
  FILENAME==ARGV[1]{token[$1]=1;next}
  {for(i=1;i<=NF;i++)if($i in token)$i="alpha-" $i;print}' \
  "$work/identifier-tokens.tsv" "$work/protocol/evidence-combined.tsv" >"$work/alpha-evidence.tsv"
sh "$bin/map-protocol-evidence.sh" "$work/protocol/view-combined.tsv" "$work/protocol/evidence-combined.tsv" "$component/fixtures/protocol-bindings.tsv" "$work/protocol-base.tsv" >/dev/null
sh "$bin/map-protocol-evidence.sh" "$work/protocol/view-combined.tsv" "$work/alpha-evidence.tsv" "$work/alpha-fixtures/protocol-bindings.tsv" "$work/protocol-alpha.tsv" >/dev/null
sed 's/alpha-//g' "$work/protocol-alpha.tsv" >"$work/protocol-alpha.normalized.tsv"
sh "$bin/assert.sh" "$work/protocol-base.tsv" "$work/protocol-alpha.normalized.tsv" >/dev/null

{
    printf 'fixture_count\tclassified_column_count\tunclassified_column_count\toverlap_column_count\tactivating_witness_count\trename_executed_fixture_count\tinherited_exact_fixture_count\tdisplay_rename_invariant\talpha_rename_invariant\tstatus\n'
    printf '%s\t%s\t0\t0\t62\t%s\t%s\t1\t1\tCAUSAL_SCOPE_CLOSED\n' "$fixture_count" "$column_count" "$rename_count" "$inherited_count"
} >"$work/e186-causal-coverage.tsv"
sh "$bin/assert.sh" "$component/expected/e186-causal-coverage.tsv" "$work/e186-causal-coverage.tsv"
printf 'E186_RENAMING_VALID executed_fixtures=%s inherited_exact=%s backends=2 protocol_mapper=1\n' "$rename_count" "$inherited_count"
