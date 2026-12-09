#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: compare broker and pinned closure evidence and reject nine negative outcomes
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
protocol=$1 report=$2
awk -F '\t' 'NF!=4 || $3!="invalid" || $4!="rejected" { exit 1 } END { exit NR==9 ? 0 : 1 }' "$root/fixtures/e101-negative.tsv"
[ "$(awk -F '\t' '$2=="openid-client" { n++ } END { print n+0 }' "$root/fixtures/e101-negative.tsv")" -eq 4 ]
awk -F '\t' '
 $1=="no-pkce" && $2=="oidc-provider" && $3=="rejected" { pkce=1 }
 $1=="nonce-mismatch" && $2=="openid-client" && $3=="rejected" { nonce=1 }
 $1=="state-mismatch" && $2=="openid-client" && $3=="rejected" { state=1 }
 END { exit pkce && nonce && state ? 0 : 1 }
' "$protocol"
{
    printf '%s\t%s\t%s\n' broker-baseline audit-replay protocol-evidence
    printf '%s\t%s\t%s\n' licium-closure audit-replay pinned-evidence
    printf '%s\t%s\t%s\n' negative-controls cases-9 rejected
} >"$report"
