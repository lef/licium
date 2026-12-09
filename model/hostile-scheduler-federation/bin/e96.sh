#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: execute the actual two-OP Authorization Code and PKCE browser flow
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
out=$1 report=$2
node22=${NODE22:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
server="$root/../protocol-integration-proof/engine-selection/oidc-provider/federation/run.mjs"
[ "$($node22 --version)" = v22.22.2 ] || { printf 'FEDERATION_NODE_VERSION_INVALID\n' >&2; exit 1; }
"$node22" "$server" "$out" >"$out.stdout" 2>"$out.stderr"
grep -Fx -q FEDERATION_ACTUAL_FLOW_VALID "$out.stdout"
cp "$out/flow.tsv" "$report"
