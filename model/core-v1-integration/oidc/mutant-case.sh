#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: inject and observe one protocol-boundary Core v1 mutation
# Globals: NODE may select the pinned Node executable
# Arguments: IV15 or IV16
# Outputs: one dedicated marker after observing the semantic violation
# Returns: zero only when the targeted OIDC/Core boundary is violated
# State Effects: creates and removes fresh temporary state and one loopback listener
# Idempotency: repeated runs produce the same marker
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
id=${1:-}
node=${NODE:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-oidc-mutant-${id}.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
case $id in
    IV15)
        port=$((58000 + ($$ % 700)))
        CORE_V1_MUTANT=$id "$node" "$root/oidc/run.mjs" "$root" "$work" "$port" >"$work/stdout" 2>"$work/stderr"
        grep -Fx 'CORE_V1_OIDC_FLOW_VALID' "$work/stdout" >/dev/null
        grep -Fx "valid$(printf '\t')entity-lef$(printf '\t')oidc_nonce$(printf '\t')nonce-valid" \
            "$work/adapter-core-relations.tsv" >/dev/null
        marker=IV15_OIDC_VOCABULARY_LEAKED
        ;;
    IV16)
        port=$((58000 + ($$ % 700)))
        CORE_V1_MUTANT=$id "$node" "$root/oidc/run.mjs" "$root" "$work" "$port" >"$work/stdout" 2>"$work/stderr"
        grep -Fx 'CORE_V1_OIDC_FLOW_VALID' "$work/stdout" >/dev/null
        ! cmp -s "$work/pre-claims-projection.tsv" "$root/expected/oidc-projection.tsv"
        marker=IV16_OIDC_PROJECTION_DRIFT
        ;;
    *) printf 'CORE_V1_OIDC_MUTANT_UNKNOWN\n' >&2; exit 2;;
esac
printf '%s\n' "$marker"
