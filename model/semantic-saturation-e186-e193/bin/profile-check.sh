#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: pinned dev-sh consumer profile verifier
# SPEC: specs/contract.md
# Description:pinned dev-sh consumer profile verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_PROFILE_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
lock=$repo/.contextus/project/dev-sh-profile.lock.tsv
dev_sh=${CONTEXTUS_DEV_SH:-$repo/../contextus-dev-sh}
[ -d "$dev_sh/.git" ] || { printf 'E186_DEV_SH_CHECKOUT_MISSING\n' >&2; exit 1; }
expected=$(awk -F '\t' '$1=="revision"{print $2}' "$lock")
actual=$(git -C "$dev_sh" rev-parse HEAD)
[ "$actual" = "$expected" ] || { printf 'E186_DEV_SH_REVISION_MISMATCH expected=%s actual=%s\n' "$expected" "$actual" >&2; exit 1; }
scope=$(awk -F '\t' '$1=="scope"{print $2}' "$lock")
case ,$scope, in *,model/semantic-saturation-e186-e193,*) ;; *) printf 'E186_DEV_SH_SCOPE_MISSING\n' >&2; exit 1 ;; esac
checker=$dev_sh/bin/dev-sh-profile-check.sh
sh "$checker" tools
sh "$checker" project "$component"
sh "$checker" tests "$component"
printf 'LICIUM_E186_E193_DEV_SH_PROFILE_VALID\n'
