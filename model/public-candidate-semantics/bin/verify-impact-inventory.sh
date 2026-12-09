#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-helper
# SPEC: specs/testing.md
# Description: expand declared Git roots into a complete, sorted leaf-object inventory
# Globals: none
# Arguments: REPOSITORY REVISION SUITE ROOTS_FIXTURE OUTFILE
# Outputs: OUTFILE with suite, path, mode, object type, and Git object ID
# Returns: zero only for a closed declaration with existing roots and required roles
# State Effects: atomically replaces OUTFILE through a sibling temporary file
# Idempotency: the same Git tree and root declaration produce byte-identical output
set -eu

[ "$#" -eq 5 ] || { printf 'E164_IMPACT_INVENTORY_USAGE\n' >&2; exit 2; }
repo=$1
revision=$2
suite=$3
roots=$4
outfile=$5
tab=$(printf '\t')
tmp=$outfile.tmp.$$
trap 'rm -f "$tmp" "$tmp.rows" "$tmp.roots"' EXIT HUP INT TERM

git -C "$repo" cat-file -e "$revision^{commit}" 2>/dev/null || {
    printf 'E164_IMPACT_REVISION_MISSING: suite=%s revision=%s\n' "$suite" "$revision" >&2
    exit 1
}

awk -F '\t' -v suite="$suite" '
    NR == 1 {
        if ($0 != "suite_id\troot_role\troot_path") exit 2
        next
    }
    $1 == suite {
        if ($2 == "" || $3 == "" || seen[$2 SUBSEP $3]++) exit 3
        print $2 "\t" $3
        roles[$2]++
    }
    END {
        if (roles["entrypoint"] != 1 || roles["component-tree"] < 1 ||
            roles["profile"] != 1 || roles["tool-runtime-lock"] != 1) exit 4
    }
' "$roots" >"$tmp.roots" || {
    printf 'E164_IMPACT_ROOT_DECLARATION_INVALID: suite=%s\n' "$suite" >&2
    exit 1
}

: >"$tmp.rows"
while IFS="$tab" read -r role root_path; do
    case $root_path in
        /*|*..*|*"$tab"*)
            printf 'E164_IMPACT_ROOT_PATH_INVALID: suite=%s path=%s\n' "$suite" "$root_path" >&2
            exit 1
            ;;
    esac
    root_object=$(git -C "$repo" rev-parse "$revision:$root_path" 2>/dev/null) || {
        printf 'E164_CLOSURE_PATH_MISSING: suite=%s rev=%s path=%s\n' "$suite" "$revision" "$root_path" >&2
        exit 1
    }
    root_type=$(git -C "$repo" cat-file -t "$root_object")
    case $role:$root_type in
        component-tree:tree|entrypoint:blob|profile:blob|requirement:blob|schema:blob|specification:blob|tool-runtime-lock:blob|transitive-entrypoint:blob) ;;
        *)
            printf 'E164_IMPACT_ROOT_ROLE_TYPE_INVALID: suite=%s role=%s path=%s type=%s\n' "$suite" "$role" "$root_path" "$root_type" >&2
            exit 1
            ;;
    esac
    case $root_type in
        tree)
            git -C "$repo" ls-tree -r --full-tree "$revision" -- "$root_path"
            ;;
        blob|commit)
            git -C "$repo" ls-tree --full-tree "$revision" -- "$root_path"
            ;;
        *)
            printf 'E164_IMPACT_ROOT_TYPE_INVALID: suite=%s path=%s type=%s\n' "$suite" "$root_path" "$root_type" >&2
            exit 1
            ;;
    esac | awk -F '\t' -v suite="$suite" -v root="$root_path" '
        NF != 2 { exit 2 }
        {
            split($1, meta, " ")
            if (meta[1] == "" || meta[2] == "" || meta[3] == "" || meta[4] != "" || $2 == "") exit 3
            print suite "\t" $2 "\t" meta[1] "\t" meta[2] "\t" meta[3]
            found++
        }
        END { if (!found) exit 4 }
    ' >>"$tmp.rows" || {
        printf 'E164_IMPACT_ROOT_EXPANSION_INVALID: suite=%s role=%s path=%s\n' "$suite" "$role" "$root_path" >&2
        exit 1
    }
done <"$tmp.roots"

{
    printf 'suite_id\tpath\tmode\tobject_type\tobject_id\n'
    LC_ALL=C sort -u "$tmp.rows"
} >"$tmp"
[ "$(awk 'END { print NR - 1 }' "$tmp")" -gt 0 ] || {
    printf 'E164_IMPACT_EMPTY_INVENTORY: suite=%s\n' "$suite" >&2
    exit 1
}
mv "$tmp" "$outfile"
