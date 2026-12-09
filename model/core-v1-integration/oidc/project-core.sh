#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: domain
# SPEC: specs/kernel.md
# Description: derive the pinned root-left Identity projection through the actual Core v1 kernel
# Globals: none
# Arguments: CORE_V1_INTEGRATION_ROOT
# Outputs: one portable projection relation
# Returns: zero only when the frozen Source and identity mappings form one projection
# State Effects: none
# Idempotency: repeated evaluation of the same fixtures is byte-identical
set -eu

[ "$#" -eq 1 ] || { printf 'CORE_V1_OIDC_PROJECT_USAGE\n' >&2; exit 2; }
root=$1
identity="$root/fixtures/oidc-identity.tsv"
objects="$root/fixtures/base-objects.tsv"
kernel="$root/bin/kernel.sh"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-direct-projection.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
peer="$work/peer"

sh "$kernel" init "$peer" sqlite "$root/fixtures/local-a.tsv"
sh "$kernel" put-object "$peer" "$objects"
sh "$kernel" construct-root "$peer" root-base - occ-a,occ-b,assoc-display,assoc-secret,def-main,def-merge,sem-v1
sh "$kernel" validate-definition "$peer" root-base def-main receipt-main local-only A >/dev/null
sh "$kernel" record-result "$peer" result-left root-base def-main lef ja
sh "$kernel" apply-effect "$peer" effect-left none >/dev/null
view=$(sh "$kernel" evaluate "$peer" root-left def-main receipt-main)
[ "$(printf '%s\n' "$view" | awk -F '\t' '{print $1}')" = eligible ] || { printf 'CORE_V1_OIDC_VIEW_INELIGIBLE\n' >&2; exit 1; }

login=$(awk -F '\t' 'NR>1 && $1=="credential" && $4=="accepted" {print $2; found=1; exit} END{if(!found)exit 1}' "$identity")
account=$(awk -F '\t' -v login="$login" 'NR>1 && $1=="account" && $2==login {print $3; found=1; exit} END{if(!found)exit 1}' "$identity")
entity=$(awk -F '\t' -v account="$account" 'NR>1 && $1=="entity" && $2==account {print $3; found=1; exit} END{if(!found)exit 1}' "$identity")
display=$(printf '%s\n' "$view" | awk -F '\t' '{print $2}')
language=$(printf '%s\n' "$view" | awk -F '\t' '{print $3}')

printf 'subject\tdisplay-name\tpreferred-language\n'
printf '%s\t%s\t%s\n' "$entity" "$display" "$language"
