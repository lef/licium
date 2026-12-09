#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact protocol-neutral Evidence-to-local-observation mapper
# SPEC: specs/contract.md
# Description:exact protocol-neutral Evidence-to-local-observation mapper
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 4 ] || { printf 'E191_PROTOCOL_MAP_USAGE\n' >&2; exit 64; }
view=$1
evidence=$2
bindings=$3
output=$4
mutation=${LICIUM_MAP_MUTATION:-none}
case $mutation in none|ST27|ST40|ST43) ;; *) exit 64 ;; esac
[ ! -e "$output" ] || { printf 'E191_PROTOCOL_MAP_OUTPUT_EXISTS\n' >&2; exit 73; }
stage=$(mktemp -d "$output.stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
# Do not pipe validation into sort: POSIX sh observes only the last exit status.
if awk -F '\t' -v m="$mutation" -v errors="$stage/error" 'BEGIN{OFS="\t"}
 function reject(code,label){failed=code;print label > errors;exit code}
 FILENAME==ARGV[1]{view[$1 SUBSEP $2 SUBSEP $3 SUBSEP $4]=1;next}
 FILENAME==ARGV[2]{
   if(($1 in e)&&e[$1]!=$0)reject(44,"EVIDENCE_IDENTITY_COLLISION")
   e[$1]=$0;next
 }
 FILENAME==ARGV[3]&&FNR==1{next}
 FILENAME==ARGV[3]{
   split(e[$2],x,"\t")
   if(x[1]!=$2||x[6]!=$3||(m!="ST40"&&x[7]!=$4)||(m!="ST43"&&x[11]!=$5))
     reject(41,"BINDING_UNAVAILABLE")
   local=view[x[2] SUBSEP x[3] SUBSEP x[4] SUBSEP x[5]]
   if(local!=1)reject(43,"LOCAL_VIEW_UNAVAILABLE")
   # ST27 selects upper-layer producer metadata at the actual projection site.
   value=(m=="ST27"?$1:x[5])
   print x[1],$6,value,x[6],x[7],$7,local,0,(value!=x[5]);used[$2]++
 }
 END{
   if(failed)exit failed
   for(id in used){if(used[id]!=1)reject(42,"EVIDENCE_CARDINALITY_INVALID");n++}
   if(n!=2)reject(42,"EVIDENCE_CARDINALITY_INVALID")
 }' "$view" "$evidence" "$bindings" >"$stage/raw"; then
    :
else
    rc=$?
    [ ! -f "$stage/error" ] || awk '1' "$stage/error" >&2
    exit "$rc"
fi
LC_ALL=C sort "$stage/raw" >"$stage/body"
{
    printf 'evidence_id\ttarget_record_id\tvalue\toccurrence_id\tbinding_ref\tprovenance_ref\tlocal_evaluation\tcopied_foreign_result\tprotocol_vocabulary\n'
    awk '1' "$stage/body"
} >"$stage/result"
rows=$(awk 'END{print NR+0}' "$stage/body")
mv "$stage/result" "$output"
printf 'E191_PROTOCOL_EVIDENCE_MAPPED rows=%s\n' "$rows"
