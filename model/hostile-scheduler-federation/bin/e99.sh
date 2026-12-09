#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test
# SPEC: specs/federation.md
# Description: verify downstream subject ownership and assurance non-escalation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
evidence=$1 claims=$2 report=$3
grep -F -q '"subject": "upstream-alice"' "$evidence"
grep -F -q '"assurance": "aal1"' "$evidence"
grep -F -q '"sub": "sub-b-alice-v1"' "$claims"
! grep -F -q '"sub": "upstream-alice"' "$claims"
awk -F '\t' '
 $2=="upstream-alice" && $4==$5 && $6=="issued" { issued=1; subject[$3]=$2 }
 $2=="upstream-bob" && ($3 in subject) && $6=="subject-collision" { collision=1 }
 $2=="upstream-carol" && $4!=$5 && $6=="assurance-escalation" { escalation=1 }
 END { exit issued && collision && escalation ? 0 : 1 }
' "$root/fixtures/e99-mapping.tsv"
printf '%s\n' \
 'assurance	upstream-to-downstream	not-escalated' \
 'subject-collision	mapping	rejected' \
 'subject-issuer	issuer-b	owned' >"$report"
