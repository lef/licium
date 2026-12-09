#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: execute actual OIDC Authorization Code plus S256 PKCE and verify the Core v1 projection boundary
# Globals: NODE may select the pinned Node 22.22.2 executable; TMPDIR may select temporary storage
# Arguments: none
# Outputs: exact-relation PASS rows and the Core v1 OIDC integration marker
# Returns: zero only when positive flow, negative controls, independent projections, and leakage gates pass
# State Effects: creates and removes only one fresh temporary output root and a loopback OIDC listener
# Idempotency: each run uses fresh OIDC provider state and frozen projection oracles
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
assert="$root/bin/assert.sh"
node=${NODE:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
NODE=$node
export NODE
[ -x "$node" ] && [ "$("$node" --version)" = v22.22.2 ] || {
    printf 'CORE_V1_OIDC_NODE_VERSION_INVALID\n' >&2
    exit 1
}
deps="$root/../protocol-integration-proof/engine-selection/oidc-provider/node_modules"
[ -d "$deps/oidc-provider" ] && [ -d "$deps/openid-client" ] || {
    printf 'CORE_V1_OIDC_DEPENDENCIES_MISSING\n' >&2
    exit 1
}
package="$root/../protocol-integration-proof/engine-selection/oidc-provider/package.json"
if ! grep -F '"oidc-provider": "9.11.1"' "$package" >/dev/null ||
   ! grep -F '"openid-client": "6.8.4"' "$package" >/dev/null; then
    printf 'CORE_V1_OIDC_DEPENDENCY_VERSION_INVALID\n' >&2
    exit 1
fi

work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-oidc.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
port=$((57000 + ($$ % 700)))

sh "$root/oidc/project-core.sh" "$root" >"$work/direct-core-projection.tsv"
"$node" "$root/oidc/run.mjs" "$root" "$work" "$port" >"$work/runner.out" 2>"$work/runner.err" || {
    sed -n '1,160p' "$work/runner.err" >&2
    exit 1
}
grep -Fx 'CORE_V1_OIDC_FLOW_VALID' "$work/runner.out" >/dev/null
if sed -n '/^oidc-provider \(WARNING\|NOTICE\): /!p' "$work/runner.err" | grep . >/dev/null; then
    printf 'CORE_V1_OIDC_UNEXPECTED_STDERR\n' >&2
    sed -n '/^oidc-provider \(WARNING\|NOTICE\): /!p' "$work/runner.err" >&2
    exit 1
fi

sh "$assert" "$work/direct-core-projection.tsv" "$root/expected/oidc-projection.tsv"
sh "$assert" "$work/pre-claims-projection.tsv" "$root/expected/oidc-projection.tsv"
sh "$assert" "$work/oidc-controls.tsv" "$root/expected/oidc-controls.tsv"

grep -F "subject-substitution$(printf '\t')" "$work/token-responses.log" >/dev/null
grep -F "subject-substitution$(printf '\t')" "$work/decoded-claims.log" >/dev/null
grep -Fx "subject-substitution$(printf '\t')subject-mallory$(printf '\t')rejected" "$work/adapter-decisions.log" >/dev/null
for artifact in "$work/accepted-mappings.log" "$work/userinfo.log" "$work/adapter-core-relations.tsv"; do
    if awk -F '\t' '$1=="subject-substitution"{found=1} END{exit !found}' "$artifact"; then
        printf 'CORE_V1_OIDC_SUBJECT_ARTIFACT_LEAK: %s\n' "$artifact" >&2
        exit 1
    fi
done
grep -Fx "wrong-audience$(printf '\t')correct-expectations$(printf '\t')accepted$(printf '\t')-" "$work/token-validation.log" >/dev/null
grep -Fx "wrong-audience$(printf '\t')target-expectation$(printf '\t')JWTClaimValidationFailed$(printf '\t')unexpected \"aud\" claim value" "$work/token-validation.log" >/dev/null
grep -Fx "wrong-nonce$(printf '\t')correct-expectations$(printf '\t')accepted$(printf '\t')-" "$work/token-validation.log" >/dev/null
grep -Fx "wrong-nonce$(printf '\t')target-expectation$(printf '\t')OIDCNonceMismatch$(printf '\t')unexpected \"nonce\" claim value" "$work/token-validation.log" >/dev/null

grep -F 'SECRET-E148' "$root/fixtures/base-objects.tsv" >/dev/null || {
    printf 'CORE_V1_OIDC_SECRET_SOURCE_MISSING\n' >&2
    exit 1
}
if grep -F 'SECRET-E148' \
    "$work/direct-core-projection.tsv" "$work/pre-claims-projection.tsv" \
    "$work/redirects.log" "$work/token-responses.log" "$work/decoded-claims.log" \
    "$work/userinfo.log" "$work/adapter-decisions.log" "$work/accepted-mappings.log" \
    "$work/adapter-core-relations.tsv" "$work/engine.log" "$work/runner.out" "$work/runner.err" >/dev/null; then
    printf 'CORE_V1_OIDC_SECRET_LEAK\n' >&2
    exit 1
fi

cat "$root/fixtures/oidc-identity.tsv" "$root/fixtures/base-objects.tsv" \
    "$root/fixtures/evaluation-requests.tsv" \
    "$work/direct-core-projection.tsv" "$work/pre-claims-projection.tsv" \
    "$work/adapter-core-relations.tsv" >"$work/core-surfaces.tsv"
if grep -E -i 'authorization[_-]?code|code[_-]?verifier|id[_-]?token|access[_-]?token|nonce|cookie|pkce|redirect[_-]?uri|client[_-]?id|(^|[^[:alnum:]_])oidc([^[:alnum:]_]|$)|(^|[^[:alnum:]_])jwt([^[:alnum:]_]|$)' \
    "$work/core-surfaces.tsv" >/dev/null; then
    printf 'CORE_V1_OIDC_PROTOCOL_LEAK\n' >&2
    exit 1
fi

{
    sh "$root/oidc/mutant-case.sh" IV15
    sh "$root/oidc/mutant-case.sh" IV16
} >"$work/oidc-mutation-markers.tsv"
sed -n '15,16p' "$root/expected/mutation-markers.tsv" >"$work/expected-oidc-mutation-markers.tsv"
sh "$assert" "$work/oidc-mutation-markers.tsv" "$work/expected-oidc-mutation-markers.tsv"

printf 'CORE_V1_OIDC_INTEGRATION_VALID\n'
sh "$root/bin/run-living-test-tier.sh" run integration
printf 'CORE_V1_INTEGRATION_VALID\n'
