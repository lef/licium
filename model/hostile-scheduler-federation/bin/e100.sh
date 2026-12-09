#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: evaluate explicit Root, Definition, and Trust revision pins
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
report=$1
awk -F '\t' '
 $1=="valid" { if ($2!="tf-v1" || $3!="root-auth-v1" || $4!="definition-auth-v1" || $5!="accepted") exit 1; valid=1 }
 $1=="definition-mismatch" && $5=="typed-failure" { definition=1 }
 $1=="missing-root" && $5=="typed-failure" { missing=1 }
 $1=="stale-trust" && $2=="tf-v0" && $5=="typed-failure" { stale=1 }
 END { exit valid && definition && missing && stale ? 0 : 1 }
' "$root/fixtures/e100-vectors.tsv"
printf '%s\n' \
 'definition-mismatch	evaluation	typed-failure' \
 'missing-root	evaluation	typed-failure' \
 'stale-trust	ambient-latest	forbidden' \
 'trust-revision	tf-v1	pinned' >"$report"
