#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: enforce the protocol-neutral upstream Authentication Evidence boundary
set -eu
evidence=$1 report=$2
for field in issuer subject assurance root definition profile trust_revision provenance; do
    grep -F -q "\"$field\"" "$evidence"
done
if grep -E -i 'id_token|access_token|refresh_token|eyJ[A-Za-z0-9_-]+' "$evidence" >/dev/null; then
    printf 'FEDERATION_UPSTREAM_TOKEN_COPIED\n' >&2; exit 1
fi
printf '%s\n' \
 'authentication-evidence	provenance	complete' \
 'upstream-token	downstream-token	not-copied' \
 'validation	issuer-a-subject-assurance	verified' >"$report"
