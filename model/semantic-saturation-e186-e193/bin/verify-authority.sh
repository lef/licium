#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact semantic authority path and Git-blob verifier
# SPEC: specs/contract.md
# Description:exact semantic authority path and Git-blob verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_AUTHORITY_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
manifest=$component/fixtures/authority-manifest.tsv
[ -f "$manifest" ] || { printf 'E186_AUTHORITY_MANIFEST_MISSING\n' >&2; exit 1; }
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete 2>/dev/null || true' EXIT HUP INT TERM
find "$component/fixtures" -type f ! -name authority-manifest.tsv -printf 'model/semantic-saturation-e186-e193/fixtures/%P\n' >"$tmp/fixture-paths"
{
    awk '1' "$tmp/fixture-paths"
    find "$component/expected" -type f -printf 'model/semantic-saturation-e186-e193/expected/%P\n'
    find "$component/specs" -type f -printf 'model/semantic-saturation-e186-e193/specs/%P\n'
    printf '%s\n' model/PLAN-E186-E193.md model/ACCEPTANCE-E186-E193.md .contextus/project/dev-sh-profile.lock.tsv
} | LC_ALL=C sort >"$tmp/expected-paths"
awk -F '\t' 'NR==1{if(!($1=="authority_revision"&&$2=="path"&&$3=="blob_id"&&$4=="role"))exit 1;next}{if(NF!=4||$1==""||$2==""||$3!~/^[0-9a-f]{40}$/||$4!~/^(fixture|expected|spec|requirements|tool-lock)$/||seen[$2]++)exit 1;print $2}' "$manifest" >"$tmp/manifest-paths"
cmp "$tmp/expected-paths" "$tmp/manifest-paths"
revision=
while IFS="$(printf '\t')" read -r row_revision path blob role; do
    [ "$row_revision" = authority_revision ] && continue
    [ -z "$revision" ] && revision=$row_revision
    [ "$row_revision" = "$revision" ] || { printf 'E186_AUTHORITY_REVISION_MIXED\n' >&2; exit 1; }
    [ "$(git -C "$repo" rev-parse "$revision:$path")" = "$blob" ] || { printf 'E186_AUTHORITY_REVISION_BLOB_MISMATCH %s\n' "$path" >&2; exit 1; }
    [ "$(git -C "$repo" hash-object "$repo/$path")" = "$blob" ] || { printf 'E186_AUTHORITY_WORKTREE_DRIFT %s\n' "$path" >&2; exit 1; }
    case $role:$path in
        fixture:model/semantic-saturation-e186-e193/fixtures/*|expected:model/semantic-saturation-e186-e193/expected/*|spec:model/semantic-saturation-e186-e193/specs/*|requirements:model/PLAN-E186-E193.md|requirements:model/ACCEPTANCE-E186-E193.md|tool-lock:.contextus/project/dev-sh-profile.lock.tsv) ;;
        *) printf 'E186_AUTHORITY_ROLE_PATH_MISMATCH %s %s\n' "$role" "$path" >&2; exit 1 ;;
    esac
done <"$manifest"
git -C "$repo" cat-file -e "$revision^{commit}"
printf 'E186_AUTHORITY_VALID revision=%s paths=%s\n' "$revision" "$(awk 'END{print NR-1}' "$manifest")"
