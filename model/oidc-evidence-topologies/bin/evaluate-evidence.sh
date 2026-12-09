#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/evaluator.md
# Description: evaluate protocol-neutral broker Evidence against exact closure pins
# Globals: none
# Arguments: REQUEST_TSV CLOSURES_TSV
# Outputs: one accepted or typed rejected TSV row
# Returns: zero for a well-formed evaluation including typed rejection, nonzero for malformed input
# State Effects: none
# Idempotency: identical request and closure bytes produce identical output
set -eu
request=$1 closures=$2
[ "$(awk 'END { print NR+0 }' "$request")" -eq 1 ] || { printf 'EVIDENCE_REQUEST_CARDINALITY\n' >&2; exit 1; }
awk -F '\t' -v OFS='\t' '
 FILENAME==ARGV[1] {
   if (NF!=12) { print "EVIDENCE_REQUEST_SHAPE" > "/dev/stderr"; exit 2 }
   topology=$1; broker=$2; root=$3; definition=$4; profile=$5; trust=$6
   input_assurance=$7; parents=$8; roots=$9; producer=$10; subject=$11; mode=$12
   next
 }
 $1==topology && $2==broker {
   found=1; expected_root=$3; expected_definition=$4; expected_profile=$5
   expected_trust=$6; prefix=$7; output_assurance=$8; required=$9; forbidden=$10
 }
 END {
   if (!found) { print "rejected", "closure-missing", broker; exit }
   if (root!=expected_root || definition!=expected_definition || profile!=expected_profile || trust!=expected_trust) {
     print "rejected", "pin-mismatch", broker; exit
   }
   n=split(roots, part, ","); for (i=1;i<=n;i++) if (part[i]!="" && part[i]!="-") distinct[part[i]]=1
   for (root_ref in distinct) count++
   if (mode=="and" && count<required) { print "rejected", "insufficient-independent-evidence", broker; exit }
   rank["aal1"]=1; rank["aal2"]=2; rank["aal3"]=3
   if (!(input_assurance in rank) || !(output_assurance in rank) || rank[output_assurance]>rank[input_assurance]) {
     print "rejected", "assurance-escalation", broker; exit
   }
   print "accepted", prefix subject, output_assurance, parents, roots, expected_root, expected_definition, expected_profile, expected_trust, producer
 }
' "$request" "$closures"
