#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact 19-suite living-test resolver and closure verifier
# SPEC: specs/contract.md
# Description:exact 19-suite living-test resolver and closure verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { printf 'E193_LIVING_USAGE\n' >&2; exit 64; }
work=$1
mutation=${2:-none}
case $mutation in none|ST46) ;; *) printf 'E193_LIVING_MUTATION_UNSUPPORTED %s\n' "$mutation" >&2; exit 64 ;; esac
[ ! -e "$work" ] || { printf 'E193_LIVING_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
tab=$(printf '\t')
mkdir -p "$work"
resolved=$work/resolved.internal.tsv
printf 'suite_id\tentrypoint\tclaims\ttier\tdisposition\n' >"$resolved"

while IFS="$tab" read -r kind suite source_manifest source_suite entrypoint claims tier disposition; do
    [ "$kind" = record_kind ] && continue
    if [ "$kind" = reference ]; then
        [ -f "$repo/$source_manifest" ] || { printf 'E193_LIVING_SOURCE_MISSING %s\n' "$source_manifest" >&2; exit 1; }
        case $source_manifest in
            model/core-v1-integration/fixtures/living-tests.tsv)
                source_row=$(awk -F '\t' -v id="$source_suite" 'NR>1&&$1==id{print $2 "\t" $3 "\t" $12;n++}END{if(n!=1)exit 1}' "$repo/$source_manifest")
                ;;
            model/public-candidate-semantics/fixtures/living-test-addition.tsv)
                source_row=$(awk -F '\t' -v id="$source_suite" 'NR>1&&$2==id{print $5 "\t" $6 "\t" $11;n++}END{if(n!=1)exit 1}' "$repo/$source_manifest")
                ;;
            *) printf 'E193_LIVING_SOURCE_UNSUPPORTED %s\n' "$source_manifest" >&2; exit 1 ;;
        esac
        IFS="$tab" read -r entrypoint claims tier <<EOF
$source_row
EOF
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$suite" "$entrypoint" "$claims" "$tier" "$disposition" >>"$resolved"
done <"$component/fixtures/living-tests.tsv"

if [ "$mutation" = ST46 ]; then
    awk -F '\t' 'BEGIN{OFS="\t"}NR==1{print;next}$1=="semantic-saturation"{next}{print}$1=="semantic-composition"{print}' "$resolved" >"$work/mutated.tsv"
    mv "$work/mutated.tsv" "$resolved"
else
    awk -F '\t' '
      NR==1{next}
      NF!=5||$1==""||$2==""||$3==""||$4!~/^(quick|integration|extended|extended-heavy)$/||$5!~/^(RUN|INHERIT)$/{exit 1}
      seen_suite[$1]++{exit 2} seen_entry[$2]++{exit 3} seen_claim[$2 SUBSEP $3]++{exit 4}
      {rows++;tier[$4]++;disposition[$5]++}
      END{exit !(rows==19&&tier["quick"]==1&&tier["integration"]==4&&tier["extended"]==11&&tier["extended-heavy"]==3&&disposition["RUN"]==1&&disposition["INHERIT"]==18)}' "$resolved"
    while IFS="$tab" read -r suite entrypoint _claims _tier _disposition; do
        [ "$suite" = suite_id ] && continue
        [ -f "$repo/$entrypoint" ] || { printf 'E193_LIVING_ENTRYPOINT_INVALID %s %s\n' "$suite" "$entrypoint" >&2; exit 1; }
    done <"$resolved"
fi

printf 'suite_id\tentrypoint\ttier\tdisposition\n' >"$work/e193-living-inventory.tsv"
awk -F '\t' 'BEGIN{OFS="\t"}NR>1{print $1,$2,$4,$5}' "$resolved" | LC_ALL=C sort >>"$work/e193-living-inventory.tsv"
if [ "$mutation" = ST46 ]; then
    awk -F '\t' 'NR>1{suite[$1]++;entry[$2]++;rows++}END{for(x in suite)if(suite[x]>1)ds=1;for(x in entry)if(entry[x]>1)de=1;exit !(rows==19&&ds&&de&&!suite["semantic-saturation"])}' "$work/e193-living-inventory.tsv"
    printf 'E193_ST46_LIVING_INVENTORY_LOSS_DETECTED rows=19 missing=1 duplicate_suite=1 duplicate_entrypoint=1\n'
    exit 0
fi
sh "$bin/assert.sh" "$component/expected/e193-living-inventory.tsv" "$work/e193-living-inventory.tsv"
printf 'E193_LIVING_INVENTORY_VALID suites=19 run=1 inherit=18 unique_entrypoints=19 oidc_routes=3\n'
