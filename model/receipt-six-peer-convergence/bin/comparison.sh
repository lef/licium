#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: compare exact local-only and synchronized evidence without ranking
# Globals: none
# Arguments: physical, availability, ledger, lifecycle, and eligibility report paths
# Outputs: seven deterministic placement-comparison metrics
# Returns: zero on complete input relations and nonzero on missing observations
# State Effects: reads supplied reports without modifying them
# Idempotency: repeated execution over the same reports produces identical metrics
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
physical=${1:?physical required}
availability=${2:?availability required}
ledger=${3:?ledger required}
lifecycle=${4:?lifecycle required}
eligibility=${5:?eligibility required}
common_local=$(awk -F '\t' '$1=="local-only"&&$2=="A"{print $3}' "$physical")
common_sync=$(awk -F '\t' '$1=="synchronized"&&$2=="A"{print $3}' "$physical")
receipt_local=$(awk -F '\t' '$1=="local-only"&&$2=="A"{print $4}' "$physical")
receipt_sync=$(awk -F '\t' '$1=="synchronized"&&$2=="A"{print $4}' "$physical")
local_rows=$(awk -F '\t' '$1=="local-only"{n+=$4}END{print n+0}' "$availability")
executions=$(awk -F '\t' 'FNR>1&&NF{n++}END{print n+0}' "$ledger")
replay_local=$(awk -F '\t' '$1=="local-only"{print $7}' "$lifecycle")
replay_sync=$(awk -F '\t' '$1=="synchronized"{print $7}' "$lifecycle")
local_count=$(awk -F '\t' '$2=="local-only"&&$3=="eligible"{n++}END{print n+0}' "$eligibility")
sync_count=$(awk -F '\t' '$2=="synchronized"&&$3=="eligible"{n++}END{print n+0}' "$eligibility")
absent=$(awk -F '\t' '
  NR==FNR{if(FNR>1&&$1~/^Q(02|05|07|10)$/)selected[$1]=1;next}
  FNR>1&&NF&&$2=="local-only"{local[$1]=$3;next}
  FNR>1&&NF&&$2=="synchronized"{synchronized[$1]=$3;next}
  END{for(q in selected)if(local[q]=="RECEIPT_NOT_AVAILABLE"&&synchronized[q]=="eligible")n++;print n+0}
' "$root/fixtures/requests.tsv" "$eligibility")
printf 'metric\tlocal-only\tsynchronized\n'
printf 'common_repository_objects_per_peer\t%s\t%s\n' "$common_local" "$common_sync"
printf 'receipt_repository_objects_per_peer\t%s\t%s\n' "$receipt_local" "$receipt_sync"
printf 'peer_local_receipt_rows_total\t%s\t0\n' "$local_rows"
printf 'validation_executions\t%s\t%s\n' "$executions" "$executions"
printf 'replay_created_effects\t%s\t%s\n' "$replay_local" "$replay_sync"
printf 'portable_eligible_requests\t%s\t%s\n' "$local_count" "$sync_count"
printf 'capable_local_accepted_receipt_executions_absent_from_ledger\t%s\t0\n\n' "$absent"
