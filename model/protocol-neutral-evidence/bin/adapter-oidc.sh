#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/contract.md
# Description: derive one protocol-neutral Evidence record from verified OIDC output
# Arguments: VERIFIED_EVIDENCE_JSON EXPLICIT_MAPPING
# Outputs: one eleven-role Evidence record
# Returns: zero only when an exact explicit mapping exists
# State Effects: none
# Idempotency: same inputs produce the same bytes
set -eu

[ "$#" -eq 2 ] || { printf 'usage: adapter-oidc.sh EVIDENCE_JSON MAPPING\n' >&2; exit 2; }
artifact=$1
mapping=$2
[ -f "$artifact" ] && [ -f "$mapping" ] || { printf 'E119_INPUT_UNAVAILABLE\n' >&2; exit 2; }

issuer=$(sed -n 's/^[[:space:]]*"issuer": "\([^"]*\)",*$/\1/p' "$artifact")
subject=$(sed -n 's/^[[:space:]]*"subject": "\([^"]*\)",*$/\1/p' "$artifact")
[ -n "$issuer" ] && [ -n "$subject" ] || { printf 'E119_VERIFIED_OUTPUT_SHAPE\n' >&2; exit 2; }
external=$issuer#$subject

LC_ALL=C awk -F '\t' -v OFS='\t' -v external="$external" '
  NF != 13 { print "E119_MAPPING_SHAPE" > "/dev/stderr"; exit 2 }
  $1=="source-a" && $2==external {
    if (found++) { print "E119_MAPPING_AMBIGUOUS" > "/dev/stderr"; exit 2 }
    print $7,$3,$4,$5,$6,$8,$9,$10,$11,$12,$13
  }
  END { if (!found) { print "E119_MAPPING_UNAVAILABLE" > "/dev/stderr"; exit 2 } }
' "$mapping"
