#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: plumbing
# SPEC: specs/contract.md
# Description: evaluate experiment-local protocol-neutral Evidence records
# Arguments: RECORDS MODE(view|evidence|all)
# Outputs: canonical selected View and/or Evidence projection
# Returns: zero only for a complete eleven-role input
# State Effects: none
# Idempotency: same bytes and mode produce the same bytes
set -eu

[ "$#" -eq 2 ] || { printf 'usage: evaluate.sh RECORDS MODE\n' >&2; exit 2; }
records=$1
mode=$2
[ -f "$records" ] || { printf 'E118_INPUT_UNAVAILABLE\n' >&2; exit 2; }
case $mode in view|evidence|all) ;; *) printf 'E118_MODE_UNSUPPORTED\n' >&2; exit 2;; esac

validate='BEGIN { FS="\t" }
NF != 11 { print "E118_RECORD_SHAPE" > "/dev/stderr"; exit 2 }
{
  for (i=1; i<=11; i++) if ($i=="") { print "E118_RECORD_INCOMPLETE" > "/dev/stderr"; exit 2 }
  row=$0
  if (($1 in seen) && seen[$1]!=row) { print "E118_EVIDENCE_COLLISION" > "/dev/stderr"; exit 2 }
  seen[$1]=row
}
END { if (NR==0) { print "E118_RECORDS_EMPTY" > "/dev/stderr"; exit 2 } }'
LC_ALL=C awk "$validate" "$records"

emit_view() {
  LC_ALL=C awk -F '\t' -v OFS='\t' '{ print $2,$3,$4,$5 }' "$records" | LC_ALL=C sort -u
}

emit_evidence() {
  LC_ALL=C awk -F '\t' -v OFS='\t' '{ print $1,$6,$7,$8,$9,$10,$11 }' "$records" | LC_ALL=C sort -u
}

case $mode in
  view) emit_view ;;
  evidence) emit_evidence ;;
  all)
    emit_view | awk -F '\t' -v OFS='\t' '{ print "view",$0 }'
    emit_evidence | awk -F '\t' -v OFS='\t' '{ print "evidence",$0 }'
    ;;
esac
