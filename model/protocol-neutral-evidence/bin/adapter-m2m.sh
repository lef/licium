#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/contract.md
# Description: verify an Ed25519 upper-layer envelope and derive protocol-neutral Evidence
# Globals: OPENSSL may select the experiment verifier executable
# Arguments: ENVELOPE BASE64_SIGNATURE PUBLIC_KEY EXPLICIT_MAPPING
# Outputs: one eleven-role Evidence record only after successful verification and mapping
# Returns: non-zero with empty stdout on verification or mapping failure
# State Effects: creates and removes temporary verification state
# Idempotency: same inputs produce the same bytes
set -eu

[ "$#" -eq 4 ] || { printf 'usage: adapter-m2m.sh ENVELOPE SIGNATURE PUBLIC_KEY MAPPING\n' >&2; exit 2; }
envelope=$1
signature=$2
public_key=$3
mapping=$4
openssl=${OPENSSL:-openssl}
[ -f "$envelope" ] && [ -f "$signature" ] && [ -f "$public_key" ] && [ -f "$mapping" ] || {
  printf 'E120_INPUT_UNAVAILABLE\n' >&2; exit 2;
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
"$openssl" base64 -d -A -in "$signature" -out "$tmp/signature.bin" >/dev/null 2>&1 || {
  printf 'E120_SIGNATURE_ENCODING\n' >&2; exit 1;
}
"$openssl" pkeyutl -verify -pubin -inkey "$public_key" -rawin -in "$envelope" \
  -sigfile "$tmp/signature.bin" >/dev/null 2>&1 || { printf 'E120_SIGNATURE_INVALID\n' >&2; exit 1; }

record=$(LC_ALL=C awk -F '\t' '
  NF != 5 { print "E120_ENVELOPE_SHAPE" > "/dev/stderr"; exit 2 }
  NR > 1 { print "E120_ENVELOPE_CARDINALITY" > "/dev/stderr"; exit 2 }
  { print $1 "#" $2 "\t" $3 "\t" $4 "\t" $5 }
' "$envelope") || exit $?
external=$(printf '%s\n' "$record" | cut -f 1)
predicate=$(printf '%s\n' "$record" | cut -f 2)
value_type=$(printf '%s\n' "$record" | cut -f 3)
value=$(printf '%s\n' "$record" | cut -f 4)
[ -n "$external" ] && [ -n "$predicate" ] && [ -n "$value_type" ] && [ -n "$value" ] || {
  printf 'E120_ENVELOPE_INCOMPLETE\n' >&2; exit 2;
}

LC_ALL=C awk -F '\t' -v OFS='\t' -v external="$external" -v predicate="$predicate" \
  -v value_type="$value_type" -v value="$value" '
  NF != 13 { print "E120_MAPPING_SHAPE" > "/dev/stderr"; exit 2 }
  $1=="source-b" && $2==external && $4==predicate && $5==value_type && $6==value {
    if (found++) { print "E120_MAPPING_AMBIGUOUS" > "/dev/stderr"; exit 2 }
    print $7,$3,$4,$5,$6,$8,$9,$10,$11,$12,$13
  }
  END { if (!found) { print "E120_MAPPING_UNAVAILABLE" > "/dev/stderr"; exit 2 } }
' "$mapping"
