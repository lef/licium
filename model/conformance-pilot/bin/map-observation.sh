#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: mapper
# SPEC: MAPPING.md
# Description: map one retained S5 observation into the pilot relation record
# Globals: none
# Arguments: CASE_DIRECTORY
# Outputs: complete mapped record on stdout, INVALID reason on stderr
# Returns: zero only after required raw channels validate and map
# State Effects: creates and removes private scratch only; source is read-only
# Idempotency: repeated mapping produces identical output for unchanged input
set -eu
bad() {
    case $1 in
        MISMATCH\ *) printf '%s\n' "$1" >&2 ;;
        *) printf 'INVALID\t%s\n' "$1" >&2 ;;
    esac
    exit 1
}
[ "$#" -eq 1 ] || bad 'MALFORMED arguments'
case_dir=$1
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
dict=$here/data/input-dictionary.tsv
[ -d "$case_dir" ] || bad 'MISSING_REQUIRED case'
[ -f "$dict" ] || bad 'SOURCE_UNBOUND dictionary'
work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-map.XXXXXX") || bad 'MISSING_REQUIRED scratch'
trap 'rm -rf "$work"' EXIT HUP INT TERM
out=$work/record.tsv
: > "$out"
need_file() {
    [ -f "$1" ] || bad "MISSING_OBSERVATION $2"
    if [ -s "$1" ]; then
        last=$(tail -c 1 "$1" | od -An -t x1 | tr -d ' \n')
        [ "$last" = 0a ] || bad "MALFORMED $2.final-lf"
    fi
}
for spec in \
    'trace/checked.input.tsv input.checked' \
    'trace/attempted.input.tsv input.attempted' \
    'trace/consumed.input.tsv input.consumed' \
    'repository.before.tsv repository.before' \
    'repository.after.tsv repository.after' \
    'trace/selected.tsv result.selected' \
    'trace/provenance.tsv result.provenance' \
    'trace/bindings.tsv bindings' \
    'trace/checked.heads.tsv head.checked' \
    'trace/used.heads.tsv head.use' \
    'trace/capabilities.tsv capabilities' \
    'trace/checked.local.tsv local.checked' \
    'trace/used.local.tsv local.used' \
    'hook.tsv hook' 'stdout stdout' 'stderr raw.stderr' 'exit-status raw.status'; do
    path=${spec% *}
    relation=${spec##* }
    need_file "$case_dir/$path" "$relation"
done
map_inputs() {
    file=$1 relation=$2
    awk -F '\t' -v OFS='\t' -v relation="$relation" '
        NR==FNR {
            if (FNR==1) { if ($1!="alias" || NF!=11) exit 40; next }
            if (NF!=11 || ($2 in alias) || ($1 in alias_name)) exit 41
            row=$2; for (i=3;i<=11;i++) row=row OFS $i
            alias[$2]=$1; alias_name[$1]=$2; exact[$2]=row; next
        }
        {
            if (NF!=10 || !($1 in alias) || $0!=exact[$1]) exit 42
            if (relation ~ /^input\./ && (alias[$1]=="P0" || alias[$1]=="P1")) exit 44
            key=relation SUBSEP $0
            if (seen[key]++) exit 43
            print relation,alias[$1]
        }
    ' "$dict" "$file" >> "$out" || {
        rc=$?
        case $rc in
            40|41) bad 'MALFORMED input-dictionary' ;;
            42) bad "UNMAPPED_INPUT $relation" ;;
            44) bad "MALFORMED publication-in-input $relation" ;;
            43) bad "MALFORMED duplicate-$relation" ;;
            *) bad "MALFORMED $relation" ;;
        esac
    }
}
map_inputs "$case_dir/trace/checked.input.tsv" input.checked
map_inputs "$case_dir/trace/attempted.input.tsv" input.attempted
map_inputs "$case_dir/trace/consumed.input.tsv" input.consumed
map_inputs "$case_dir/repository.before.tsv" repository.before
map_inputs "$case_dir/repository.after.tsv" repository.after
awk -F '\t' -v OFS='\t' 'NF!=3 || seen[$0]++ {exit 1} {print "result.selected",$0}' "$case_dir/trace/selected.tsv" >> "$out" || bad 'MALFORMED result.selected'
awk -F '\t' -v OFS='\t' 'NF!=5 || seen[$0]++ {exit 1} {print "result.provenance",$0}' "$case_dir/trace/provenance.tsv" >> "$out" || bad 'MALFORMED result.provenance'
awk -F '\t' -v OFS='\t' '
    NF!=2 || seen[$1]++ {exit 1}
    !($1=="requested"||$1=="checked"||$1=="attempted"||$1=="definition"||$1=="receipt"||$1=="binding"||$1=="semantics"||$1=="shape") {exit 1}
    ($1=="requested"||$1=="checked"||$1=="attempted") && !($2=="s5-r0"||$2=="s5-r1") {exit 3}
    $1=="requested" {print "root.requested",($2=="s5-r0"?"R0":"R1")}
    $1=="checked" {print "root.checked",($2=="s5-r0"?"R0":"R1")}
    $1=="attempted" {print "root.attempted",($2=="s5-r0"?"R0":"R1")}
    $1=="definition" {print "binding.definition",$2}
    $1=="receipt" {print "binding.receipt",$2}
    $1=="binding" {print "binding.binding",$2}
    $1=="semantics" {print "binding.semantics",$2}
    $1=="shape" {print "binding.shape",$2}
    END {
        if (NR!=8) exit 2
        if (!("requested" in seen) || !("checked" in seen) ||
            !("attempted" in seen) || !("definition" in seen) ||
            !("receipt" in seen) || !("binding" in seen) ||
            !("semantics" in seen) || !("shape" in seen)) exit 2
    }
' "$case_dir/trace/bindings.tsv" >> "$out" || bad 'MALFORMED bindings'
awk -F '\t' -v OFS='\t' 'NF!=1 || NR>1 || !($1=="s5-r0"||$1=="s5-r1") {exit 1} {print "head.checked",($1=="s5-r0"?"R0":"R1")} END{if(NR!=1)exit 1}' "$case_dir/trace/checked.heads.tsv" >> "$out" || bad 'MALFORMED head.checked'
awk -F '\t' -v OFS='\t' 'NF!=1 || NR>1 || !($1=="s5-r0"||$1=="s5-r1") {exit 1} {print "head.use",($1=="s5-r0"?"R0":"R1")} END{if(NR!=1)exit 1}' "$case_dir/trace/used.heads.tsv" >> "$out" || bad 'MALFORMED head.use'
awk -F '\t' -v OFS='\t' 'NF!=2 || !($1=="checked"||$1=="use") || !($2=="present"||$2=="missing") || seen[$1]++ {exit 1} {print "capability." $1,$2} END{if(NR!=2 || !("checked" in seen) || !("use" in seen))exit 1}' "$case_dir/trace/capabilities.tsv" >> "$out" || bad 'MALFORMED capabilities'
for tree in local.before local.after; do
    [ -d "$case_dir/$tree" ] || bad "MISSING_OBSERVATION $tree"
    find "$case_dir/$tree" -type l -print | sed "s#^$case_dir/$tree/##" | LC_ALL=C sort > "$work/$tree.symlinks"
    [ ! -s "$work/$tree.symlinks" ] || bad "INVALID symlink.$tree"
    base=$case_dir/$tree
    find "$base" -type d -print | while IFS= read -r dir; do
        [ "$dir" = "$base" ] || printf '%s\n' "${dir#"$base"/}"
    done | LC_ALL=C sort > "$work/$tree.dirs"
    find "$case_dir/$tree" -type f -print | sed "s#^$case_dir/$tree/##" | LC_ALL=C sort > "$work/$tree.paths"
    { sed 's#^#D\t#' "$work/$tree.dirs"; sed 's#^#F\t#' "$work/$tree.paths"; } | LC_ALL=C sort > "$work/$tree.tree"
    [ -s "$work/$tree.paths" ] || bad "MISSING_OBSERVATION $tree"
done
cmp -s "$work/local.before.tree" "$work/local.after.tree" || bad 'UNSUPPORTED_LOCAL_STATE local.tree'
while IFS= read -r path; do
    cmp -s "$case_dir/local.before/$path" "$case_dir/local.after/$path" || bad "UNSUPPORTED_LOCAL_STATE $path"
done < "$work/local.before.paths"
[ -f "$case_dir/local.before/relations.tsv" ] || bad 'MISSING_OBSERVATION local.before.relations'
[ -f "$case_dir/local.after/relations.tsv" ] || bad 'MISSING_OBSERVATION local.after.relations'
cmp -s "$case_dir/trace/checked.local.tsv" "$case_dir/local.before/relations.tsv" || bad 'UNSUPPORTED_LOCAL_STATE local.checked'
cmp -s "$case_dir/trace/used.local.tsv" "$case_dir/local.after/relations.tsv" || bad 'UNSUPPORTED_LOCAL_STATE local.used'
printf 'local.delta\tunchanged\n' >> "$out"
awk -F '\t' -v OFS='\t' 'NF==2 && NR==1 && $1=="after-check" && ($2=="s5-r0"||$2=="s5-r1") {print "hook",$1,($2=="s5-r0"?"R0":"R1"); ok=1} END{if(NR!=1)exit 1; exit !ok}' "$case_dir/hook.tsv" >> "$out" || bad 'MALFORMED hook'
awk -F '\t' -v OFS='\t' 'NF==5 && NR==1 && $1=="eligible" {print "result.status","success"; print "result.summary",$2,$3,$4,$5; ok=1} END{if(NR!=1)exit 1; exit !ok}' "$case_dir/stdout" >> "$out" || bad 'MALFORMED stdout'
[ ! -s "$case_dir/stderr" ] || bad 'UNSUPPORTED raw.stderr'
awk -F '\t' 'NF==1 && $1=="0" && NR==1 {ok=1} END{if(NR!=1)exit 1; exit !ok}' "$case_dir/exit-status" >> "$out" || bad 'MALFORMED raw.status'
printf 'raw.status\t0\nraw.stderr\tempty\n' >> "$out"
for channel in input.attempted input.checked input.consumed repository.after repository.before result.provenance result.selected; do printf 'channel\t%s\tpresent\n' "$channel" >> "$out"; done
LC_ALL=C sort "$out"
