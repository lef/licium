#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/topology.md
# Description: execute all actual six-component OIDC topology scenarios
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
node22=${NODE22:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
source="$repo/model/protocol-integration-proof/engine-selection/oidc-provider/topology/run.mjs"
out=$1
[ ! -e "$out" ] || { printf 'E102_E110_OUTPUT_EXISTS\n' >&2; exit 1; }
mkdir -p "$out"
[ "$($node22 --version)" = v22.22.2 ] || { printf 'E102_E110_NODE_VERSION_INVALID\n' >&2; exit 1; }
"$node22" "$source" "$root" "$out" >"$out/runtime.out" 2>"$out/runtime.err"
grep -Fx -q E102_E110_TOPOLOGIES_VALID "$out/runtime.out"
printf 'E102_E110_SCENARIO_VALID\n'
