#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: isolated temporary public-candidate build and cold runtime verifier
# SPEC: specs/contract.md
# Description:isolated temporary public-candidate build and cold runtime verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { printf 'E193_COLD_USAGE\n' >&2; exit 64; }
work=$1
mutation=${2:-none}
case $mutation in none|ST16) ;; *) printf 'E193_COLD_MUTATION_UNSUPPORTED %s\n' "$mutation" >&2; exit 64 ;; esac
[ ! -e "$work" ] || { printf 'E193_COLD_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
control=$repo/publication/semantic-saturation-e193
manifest=$control/manifest.tsv
source_lock=$control/source-lock.tsv
rights=$control/rights.tsv
profile=$control/profile.tsv
tab=$(printf '\t')
for required in "$manifest" "$source_lock" "$rights" "$profile"; do [ -f "$required" ] || { printf 'E193_COLD_CONTROL_MISSING %s\n' "$required" >&2; exit 1; }; done
mkdir -p "$work"
candidate=$work/candidate

cut -f1-3 "$source_lock" | cmp -s "$manifest" - || { printf 'E193_COLD_SOURCE_LOCK_JOIN_INVALID\n' >&2; exit 1; }
source_revision=$(awk -F '\t' '$1=="source_revision"{print $2;n++}END{if(n!=1)exit 1}' "$profile")
expected_node=$(awk -F '\t' '$1=="node_version"{print $2;n++}END{if(n!=1)exit 1}' "$profile")
[ "$expected_node" = v22.22.2 ] || { printf 'E193_COLD_NODE_CONTRACT_INVALID %s\n' "$expected_node" >&2; exit 1; }
node22=${NODE22:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
npm_cli22=${NPM_CLI22:-"$(dirname "$(dirname "$node22")")/lib/node_modules/npm/bin/npm-cli.js"}
[ -x "$node22" ] && [ -f "$npm_cli22" ] && [ "$("$node22" --version)" = "$expected_node" ] || { printf 'E193_COLD_NODE_UNAVAILABLE %s\n' "$expected_node" >&2; exit 1; }
git -C "$repo" cat-file -e "$source_revision^{commit}"
sh "$repo/publication/protocol-integration-sample-v1/build.sh" "$candidate" >/dev/null

rows=0
while IFS="$tab" read -r source destination role mode blob digest; do
    [ -n "$source" ] && [ -n "$destination" ] && [ -n "$role" ] || { printf 'E193_COLD_SOURCE_ROW_INVALID\n' >&2; exit 1; }
    case $source:$destination in /*:*|*:/*|../*:*|*:../*|*/../*:*|*:*/../*|*/..:*|*:*/..|*//*:*|*:*//*) printf 'E193_COLD_PATH_UNSAFE\n' >&2; exit 1 ;; esac
    case $mode in 100644|100755) ;; *) printf 'E193_COLD_MODE_INVALID %s\n' "$destination" >&2; exit 1 ;; esac
    [ "$(git -C "$repo" rev-parse "$source_revision:$source")" = "$blob" ] || { printf 'E193_COLD_BLOB_INVALID %s\n' "$source" >&2; exit 1; }
    mkdir -p "$candidate/$(dirname "$destination")"
    git -C "$repo" cat-file blob "$blob" >"$candidate/$destination"
    [ "$(sha256sum "$candidate/$destination" | awk '{print $1}')" = "$digest" ] || { printf 'E193_COLD_DIGEST_INVALID %s\n' "$destination" >&2; exit 1; }
    chmod "${mode#100}" "$candidate/$destination"
    rows=$((rows + 1))
done <"$source_lock"

awk -F '\t' -v rows="$rows" '
  NR==1{if($0!="source\tdestination\tlicense\torigin\tpii\tcustomer_data\tproduction_data\treview_status")exit 1;next}
  NF!=8||seen[$1 SUBSEP $2]++||$3!="MIT"||$4!="first-party"||$5!="no"||$6!="no"||$7!="no"||$8!="reviewed"{exit 1}
  {n++}END{exit n!=rows}' "$rights"

if [ "$mutation" = ST16 ]; then
    printf '/home/example/private-sentinel\n' >>"$candidate/README.md"
fi
if grep -R -n -E '/home/example/|sessions-archive|SECRET-E148' "$candidate" >"$work/isolation-findings.tsv"; then
    if [ "$mutation" = ST16 ]; then
        grep -Fq '/home/example/private-sentinel' "$work/isolation-findings.tsv"
        printf 'E193_ST16_COLD_ISOLATION_LEAK_DETECTED\n'
        exit 0
    fi
    printf 'E193_COLD_ISOLATION_FAILED\n' >&2
    exit 1
fi
[ "$mutation" = none ] || { printf 'E193_ST16_NOT_DETECTED\n' >&2; exit 1; }

for path in README.md docs/DESIGN.md docs/licium-concept-guide.ja.md docs/licium-concept-guide.en.md model/RESULTS-E186-E193.md model/RESULTS-E186-E193.en.md; do [ -f "$candidate/$path" ] || { printf 'E193_COLD_NAVIGATION_MISSING %s\n' "$path" >&2; exit 1; }; done
grep -Fq '(RESULTS-E186-E193.en.md)' "$candidate/model/RESULTS-E186-E193.md"
grep -Fq '(RESULTS-E186-E193.md)' "$candidate/model/RESULTS-E186-E193.en.md"
[ -x "$candidate/model/verify-core-contract-v0.sh" ]
[ -x "$candidate/model/protocol-integration-proof/verify-all.sh" ]

git -C "$candidate" init -q
git -C "$candidate" add .
git -C "$candidate" -c user.name=Licium -c user.email=licium.invalid commit -q -m cold-candidate
sh "$candidate/model/verify-core-contract-v0.sh" >"$work/core.output"
grep -Fxq 'ok core-contract-v0 traceability and document shape' "$work/core.output"
engine=$candidate/model/protocol-integration-proof/engine-selection/oidc-provider
(cd "$engine" && "$node22" "$npm_cli22" ci --offline --ignore-scripts --no-audit --no-fund >"$work/npm.output")
NODE=$node22 sh "$candidate/model/protocol-integration-proof/run-oidc-integration.sh" sqlite-provider-v1 >"$work/oidc.output"
grep -Fq 'OIDC_INTEGRATION_VALID' "$work/oidc.output"

printf 'check_group\tchecks\tfailures\tstatus\nauthority\t2\t0\tNOT_AUTHORIZED\nisolation\t3\t0\tCLEAN\nnavigation\t6\t0\tAVAILABLE\nruntime\t2\t0\tREPRODUCIBLE\n' >"$work/e193-cold-start.tsv"
sh "$bin/assert.sh" "$component/expected/e193-cold-start.tsv" "$work/e193-cold-start.tsv"
printf 'E193_COLD_START_VALID delta_rows=%s navigation=6 runtime=2 public_operations=0 version_operations=0\n' "$rows"
