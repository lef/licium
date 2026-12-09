#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive normalized Receipt closure Objects plus negative controls
# Globals: none
# Arguments: none
# Outputs: deterministic ten-field Receipt Object TSV
# Returns: zero on complete frozen-fixture processing
# State Effects: reads frozen fixtures without modifying them
# Idempotency: repeated execution produces identical Object rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
sh "$root/bin/build-objects.sh" receipts
printf 'rs:forged-scalar\treceipt_scalar\tforged-scalar\tdefinition\tdef-known\tsemantics=sem-v1\tvalidator=validator-v1\t-\t-\tshape=shape-identity;result=accepted\n'
printf 'rs:incomplete-capability\treceipt_scalar\tincomplete-capability\tdefinition\tdef-merge\tsemantics=sem-v2\tvalidator=validator-v2\t-\t-\tshape=shape-identity;result=accepted\n'
printf 'rf:incomplete-capability\treceipt_finding\tincomplete-capability\tfinding\tACCEPTED\t-\t-\t-\t-\t-\n'
printf 'rc:incomplete-capability:select\treceipt_capability\tincomplete-capability\trequires\tselect\t-\t-\t-\t-\t-\n'
printf 'ro:incomplete-capability\tvalidator_output\tincomplete-capability\trun\tcontrol-incomplete\tproducer\tB\t-\t-\t-\n'
