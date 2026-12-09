#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: independently validate frozen dynamic Definition cases with POSIX awk
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
awk -F '\t' '{
 c=$1; dec=$2; str=$3; sem=$4; cap=$5; neg=$6; size=$7; refs=$8
 if (dec=="malformed") {stage="Stored"; verdict="rejected"; reason="DECODE_FAILED"}
 else if (dec=="unknown") {stage="Stored"; verdict="retained"; reason="UNKNOWN_SCHEMA"}
 else if (str=="invalid" || refs=="no") {stage="Decoded"; verdict="rejected"; reason="MISSING_REQUIRED_REF"}
 else if (sem!="sem-v1") {stage="WellFormed"; verdict="rejected"; reason="UNSUPPORTED_SEMANTICS"}
 else if (neg=="yes") {stage="WellFormed"; verdict="rejected"; reason="NEGATIVE_CYCLE"}
 else if (size>8) {stage="WellFormed"; verdict="rejected"; reason="RESOURCE_LIMIT"}
 else if (cap!="select") {stage="Validated"; verdict="rejected"; reason="UNSUPPORTED_CAPABILITY"}
 else {stage="Validated"; verdict="accepted"; reason="ACCEPTED"}
 result=(verdict=="accepted"?1:0)
 print c "\t" stage "\t" verdict "\t" reason "\t" result
}' "$root/fixtures/validation-cases.tsv" | LC_ALL=C sort
