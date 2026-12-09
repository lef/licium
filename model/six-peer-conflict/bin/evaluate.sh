#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/evaluation.md
# Description: derive normalized Heads, Conflicts, Observation groups, and resolution views
# Globals: none
# Arguments: heads|conflicts|observations|resolutions|strategies with explicit peer and pins
# Outputs: normalized TSV result rows
# Returns: zero for complete evaluation and nonzero with stable identity for incomplete input
# State Effects: reads one peer and temporary files without changing Repository state
# Idempotency: the same peer bytes and pins produce the same normalized output
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
backend="$script_dir/backend.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM

fail() { printf '%s%s\n' "$1" "${2:+: $2}" >&2; exit 1; }

load_peer() {
    "$backend" export "$1" >"$work/objects.tsv"
}

derive_heads() {
    _kind="$1"
    awk -F '\t' -v kind="$_kind" '
        $2 == kind { ids[$1] = 1; parents[$1] = $8 }
        END {
            for (id in parents) {
                n = split(parents[id], p, ",")
                for (i = 1; i <= n; i++) if (p[i] in ids) hidden[p[i]] = 1
            }
            for (id in ids) if (!(id in hidden)) print id
        }
    ' "$work/objects.tsv" | LC_ALL=C sort | awk 'BEGIN { first=1 } { if (!first) printf ","; printf "%s", $0; first=0 } END { print "" }'
}

evaluate_conflicts() {
    _pins="$1"
    if awk -F '\t' -v pins="$_pins" '
        {
            row[$1] = $0; kind[$1] = $2; subject[$1] = $3; predicate[$1] = $4
            value[$1] = $5; lineage[$1] = $6; target[$1] = $7; members[$1] = $9
        }
        END {
            nr = split(pins, roots, ",")
            for (r = 1; r <= nr; r++) {
                if (!(roots[r] in row) || kind[roots[r]] != "root") {
                    print "E76_INCOMPLETE_ROOT: " roots[r] > "/dev/stderr"; exit 2
                }
                nm = split(members[roots[r]], m, ",")
                for (i = 1; i <= nm; i++) selected[m[i]] = 1
            }
            for (id in selected) if (!(id in row)) {
                print "E76_INCOMPLETE_ROOT: " id > "/dev/stderr"; exit 2
            }
            print "compatible\tdef-compatible\t0\tcompatible"
            strict = 0
            for (id in selected) if (kind[id] == "retract") {
                t = target[id]
                if ((t in selected) && kind[t] == "fact" && lineage[t] == lineage[id]) {
                    print "conflict-grant-retract\tdef-strict\t" t "," id "\tconflict"
                    strict = 1
                }
            }
            for (a in selected) if (kind[a] == "fact" && predicate[a] == "login")
                for (b in selected) if (a < b && kind[b] == "fact" && predicate[b] == "login" && value[a] == value[b] && subject[a] != subject[b])
                    print "conflict-unique-login\tdef-unique\t" a "," b "\tconflict"
        }
    ' "$work/objects.tsv" >"$work/conflicts.unsorted.tsv"; then
        LC_ALL=C sort "$work/conflicts.unsorted.tsv"
    else
        _evaluation_status=$?
        return "$_evaluation_status"
    fi
}

evaluate_observations() {
    awk -F '\t' '$2 == "observation" { count[$3]++; ids[$3 FS $1] = 1 }
        END { for (s in count) { unique=0; for (k in ids) { split(k,a,FS); if (a[1]==s) unique++ }
        print s "\t" count[s] "\t" unique "\tpreserved-occurrences" } }' \
        "$work/objects.tsv" | LC_ALL=C sort
}

select_ids() {
    _ids="$1"
    awk -F '\t' -v ids="$_ids" 'BEGIN { n=split(ids,a,","); for(i=1;i<=n;i++) wanted[a[i]]=1 } $1 in wanted' "$work/objects.tsv"
}

evaluate_resolutions() {
    _ids="$1"
    select_ids "$_ids" >"$work/selected.tsv"
    awk -F '\t' '$2=="resolution" { count[$5]++; ids[$5]=(ids[$5] ? ids[$5] "," : "") $1 }
        END {
            if (count["left"]) print "left\t" count["left"] "\t" ids["left"]
            if (count["right"]) print "right\t" count["right"] "\t" ids["right"]
            if (count["left"] && count["right"]) print "resolution-conflict\t2\tunresolved"
        }' "$work/selected.tsv"
}

evaluate_strategies() {
    _ids="$1"
    select_ids "$_ids" >"$work/selected.tsv"
    _opaque=$(awk 'END { print NR + 0 }' "$work/selected.tsv")
    _semantic=$(awk -F '\t' '{ seen[$5]=1 } END { for(k in seen)n++; print n+0 }' "$work/selected.tsv")
    _deterministic=$(awk -F '\t' '{ seen[$3 FS $5 FS $8]=1 } END { for(k in seen)n++; print n+0 }' "$work/selected.tsv")
    printf '%s\n' 'coordinated	1	resolved-left	coordination-required'
    printf 'deterministic-content\t%s\tunresolved\tcanonical-identity-required\n' "$_deterministic"
    printf 'opaque-object\t%s\tunresolved\tobject-heads-preserved\n' "$_opaque"
    printf 'semantic-equivalence\t%s\tunresolved\toccurrences-preserved\n' "$_semantic"
}

case "${1:-}" in
    heads) [ "$#" -eq 3 ] || fail EVALUATE_USAGE heads; load_peer "$2"; derive_heads "$3" ;;
    conflicts) [ "$#" -eq 3 ] || fail EVALUATE_USAGE conflicts; load_peer "$2"; evaluate_conflicts "$3" ;;
    observations) [ "$#" -eq 2 ] || fail EVALUATE_USAGE observations; load_peer "$2"; evaluate_observations ;;
    resolutions) [ "$#" -eq 3 ] || fail EVALUATE_USAGE resolutions; load_peer "$2"; evaluate_resolutions "$3" ;;
    strategies) [ "$#" -eq 3 ] || fail EVALUATE_USAGE strategies; load_peer "$2"; evaluate_strategies "$3" ;;
    count) [ "$#" -eq 2 ] || fail EVALUATE_USAGE count; "$backend" count "$2" ;;
    *) fail EVALUATE_USAGE 'heads|conflicts|observations|resolutions|strategies|count' ;;
esac
