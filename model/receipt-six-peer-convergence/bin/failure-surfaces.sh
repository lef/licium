#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive exact placement-specific failure surfaces from reports
# Globals: none
# Arguments: eligibility report, schedule-control report, and fresh work directory
# Outputs: deterministic placement and failure TSV rows
# Returns: zero only when every required failure witness exists
# State Effects: creates one sorted relation under the work directory
# Idempotency: a fresh work directory yields the same normalized relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
eligibility=${1:?eligibility required}
controls=${2:?schedule controls required}
work=${3:?work required}
mkdir -p "$work"
{
    awk -F '\t' '$2=="local-only" && $3=="RECEIPT_NOT_AVAILABLE"{print "local-only\tRECEIPT_NOT_AVAILABLE"; found=1} END{if(!found)exit 1}' "$eligibility"
    awk -F '\t' '
      FILENAME==ARGV[1] && FNR>1 && $3!="none"{validator[$1]=1;next}
      FILENAME==ARGV[2] && FNR>1{request_peer[$1]=$2;next}
      FILENAME==ARGV[3] && $2=="local-only" && $3=="RECEIPT_NOT_AVAILABLE" && validator[request_peer[$1]]{found=1}
      END{if(found)print "local-only\tLOCAL_REVALIDATION_REQUIRED";else exit 1}
    ' "$root/fixtures/peers.tsv" "$root/fixtures/requests.tsv" "$eligibility"
    awk -F '\t' '$2=="synchronized" && $3=="RECEIPT_NOT_VALIDATED"{print "synchronized\tRECEIPT_NOT_VALIDATED"; found=1} END{if(!found)exit 1}' "$eligibility"
    awk -F '\t' '$2=="synchronized" && $3=="RECEIPT_CLOSURE_INCOMPLETE"{print "synchronized\tRECEIPT_CLOSURE_INCOMPLETE"; found=1} END{if(!found)exit 1}' "$eligibility"
    awk -F '\t' 'FNR>1 && $8=="INPUT_CLOSURE_INCOMPLETE"{print "synchronized\tINPUT_CLOSURE_INCOMPLETE"; found=1; exit} END{if(!found)exit 1}' "$controls"
} | LC_ALL=C sort -u >"$work/sorted.tsv"
printf 'placement\tfailure\n'
awk '1' "$work/sorted.tsv"
printf '\n'
