#!/bin/sh
# Tier: 3
# Role: independent normal and backend parity verifier
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e178-normal.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
"$c/bin/evaluate-posix.sh" "$work/posix"
"$c/bin/evaluate-sqlite.sh" "$work/sqlite"
for report in taxonomy.tsv model-comparison.tsv headset.tsv history.tsv result-transport.tsv evaluation-parity.tsv observations.tsv atomicity.tsv root-pins.tsv; do
  "$c/bin/assert.sh" "$c/expected/$report" "$work/posix/$report"
  "$c/bin/assert.sh" "$c/expected/$report" "$work/sqlite/$report"
  "$c/bin/assert.sh" "$work/posix/$report" "$work/sqlite/$report"
done
"$c/bin/evaluate-convergence-posix.sh" "$work/convergence-posix.tsv"
"$c/bin/evaluate-convergence-sqlite.sh" "$work/convergence-sqlite.tsv"
"$c/bin/assert.sh" "$c/expected/convergence.tsv" "$work/convergence-posix.tsv"
"$c/bin/assert.sh" "$c/expected/convergence.tsv" "$work/convergence-sqlite.tsv"
"$c/bin/assert.sh" "$work/convergence-posix.tsv" "$work/convergence-sqlite.tsv"
"$c/bin/verify-decision.sh" "$work/posix" "$work/sqlite" "$work/convergence-posix.tsv" "$work/convergence-sqlite.tsv"
printf '%s\n' 'E178_E184_NORMAL_VALID'
