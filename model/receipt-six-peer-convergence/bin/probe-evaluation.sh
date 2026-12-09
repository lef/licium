#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: evaluate P01 before and after an interrupted transfer completes
# Globals: E140_* evaluator inputs are set explicitly for each probe
# Arguments: session state, placement, and fresh probe work directory
# Outputs: deterministic checkpoint eligibility observations
# Returns: zero on complete probe evaluation and nonzero on invalid session input
# State Effects: creates temporary probe relations under the work directory
# Idempotency: repeated execution over the same session produces identical observations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
placement=${1:?placement required}
phase=${2:?phase required}
work=${3:?work required}
mkdir -p "$work"
sh "$root/bin/receipt-inventory.sh" | awk -F '\t' '$3=="receipt-left-b-v2"{print}' >"$work/left-receipt.tsv"
: >"$work/empty-receipts.tsv"
printf 'root_ref\tdefinition\n' >"$work/root-definitions.tsv"
if [ "$phase" = final ] || [ "$placement" = local-only ]; then
  printf 'r-left\tdef-left\n' >>"$work/root-definitions.tsv"
fi
receipts="$work/left-receipt.tsv"
[ "$placement" != local-only ] || receipts="$work/empty-receipts.tsv"
E140_REQUESTS="$root/fixtures/probe-request.tsv" \
E140_REQUEST_CONTEXTS="$root/fixtures/probe-request-context.tsv" \
E140_RECEIPTS="$receipts" E140_ROOT_DEFINITIONS="$work/root-definitions.tsv" \
  sh "$root/bin/eligibility-posix.sh" >"$work/evaluation.tsv"
column=local-only; [ "$placement" != synchronized ] || column=synchronized
awk -F '\t' -v p="$column" '$1=="P01"&&$2==p{print $3;exit}' "$work/evaluation.tsv"
