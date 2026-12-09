#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual OIDC and signed M2M Evidence integration verifier
# SPEC: specs/contract.md
# Description:actual OIDC and signed M2M Evidence integration verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
case $# in 1) mutation=none;; 2) mutation=$2;; *) printf 'E191_PROTOCOL_USAGE\n' >&2; exit 64;; esac
work=$1
[ ! -e "$work" ] || { printf 'E191_PROTOCOL_WORK_EXISTS\n' >&2; exit 73; }
case $mutation in none|ST27|ST40|ST43) ;; *) exit 64;; esac
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
mkdir -p "$work"
awk -F '\t' -v repo="$repo/" 'NR>1{if($1!="model/protocol-neutral-evidence/bin/run.sh")exit 1;n++}END{if(n!=2)exit 1}' "$component/fixtures/protocol-bindings.tsv"
[ -f "$repo/model/protocol-neutral-evidence/bin/run.sh" ]
sh "$repo/model/protocol-neutral-evidence/bin/run.sh" "$work/protocol" >/dev/null

LICIUM_MAP_MUTATION=$mutation sh "$bin/map-protocol-evidence.sh" "$work/protocol/view-combined.tsv" "$work/protocol/evidence-combined.tsv" "$component/fixtures/protocol-bindings.tsv" "$work/e191-protocol-integration.tsv" >/dev/null

if [ "$mutation" = ST27 ]; then
    # Observe actual selected producer bytes, not an edited report or a flag.
    awk -F '\t' 'FNR==1{next}FILENAME==ARGV[1]{producer[$2]=$1;next}
        $3==producer[$1]{n++}END{exit n!=2}' \
        "$component/fixtures/protocol-bindings.tsv" "$work/e191-protocol-integration.tsv"
    printf 'E191_ST27_PROTOCOL_LEAK_DETECTED rows=2\n'
    exit 0
fi
sh "$bin/verify-protocol-controls.sh" "$work/protocol/view-combined.tsv" "$work/protocol/evidence-combined.tsv" \
    "$component/fixtures/protocol-bindings.tsv" "$component/fixtures/protocol-binding-controls.tsv" \
    "$work/binding-controls" "$mutation"
cp "$work/binding-controls/controls.tsv" "$work/e191-protocol-binding-controls.tsv"
if [ "$mutation" = ST40 ]; then
    awk -F '\t' '$1=="PB01"{ok=($2==1&&$3==1&&$4=="UNBOUND_EVIDENCE_MAPPED")}END{exit !(NR==3&&ok)}' "$work/e191-protocol-binding-controls.tsv"
    printf 'E191_ST40_UNBOUND_EVIDENCE_DETECTED controls=1\n'
    exit 0
fi
if [ "$mutation" = ST43 ]; then
    awk -F '\t' '$1=="PB02"{exit !($2==1&&$3==1&&$4=="SOURCE_PROVENANCE_NEAR_MISS_MAPPED")}END{if(NR!=3)exit 1}' "$work/e191-protocol-binding-controls.tsv"
    printf 'E191_ST43_SOURCE_PROVENANCE_NEAR_MISS_DETECTED controls=1\n'
    exit 0
fi
sh "$bin/assert.sh" "$component/expected/e191-protocol-integration.tsv" "$work/e191-protocol-integration.tsv"
sh "$bin/assert.sh" "$component/expected/e191-protocol-binding-controls.tsv" "$work/e191-protocol-binding-controls.tsv"
awk -F '\t' 'NR>1{if($7!=1||$8!=0||$9!=0)exit 1;o[$4]=1;p[$6]=1}END{if(length(o)!=2||length(p)!=2)exit 1}' "$work/e191-protocol-integration.tsv"
grep -Fxq "entity-lef$(printf '\t')display-name$(printf '\t')text$(printf '\t')lef" "$work/protocol/view-combined.tsv"
printf 'E191_ACTUAL_PROTOCOL_INTEGRATION_VALID producers=2 occurrences=2 provenance=2 local_evaluations=2 protocol_vocabulary=0 binding_controls=2\n'
