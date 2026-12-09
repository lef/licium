#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: freeze the finite two-OP broker topology and package identities
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
package="$root/../protocol-integration-proof/engine-selection/oidc-provider/package.json"
report=$1
grep -F -q '"oidc-provider": "9.11.1"' "$package"
grep -F -q '"openid-client": "6.8.4"' "$package"
grep -F -q 'tf-v1' "$root/fixtures/trust-framework.tsv"
printf '%s\n' \
 'broker-library	openid-client	pinned' \
 'downstream	OP-B	issuer-b' \
 'relying-party	RP-C	client-c' \
 'trust-framework	tf-v1	external-fixture' \
 'upstream	OP-A	issuer-a' >"$report"
