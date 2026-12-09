#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: generate E125-E131 reports from frozen fixtures
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
out=${1:?output directory required}
mkdir -p "$out/reports" "$out/executors"
sh "$root/bin/e125-registry.sh" > "$out/reports/e125-registry.tsv"
sh "$root/bin/e126-deletion.sh" > "$out/reports/e126-deletion.tsv"
sh "$root/bin/sqlite-closure.sh" > "$out/reports/e127-closure.tsv"
sh "$root/bin/e128-negation.sh" > "$out/reports/e128-negation.tsv"
sh "$root/bin/sqlite-validator.sh" > "$out/reports/e129-validation.tsv"
sh "$root/bin/sqlite-closure.sh" > "$out/executors/sqlite-closure.tsv"
sh "$root/bin/posix-closure.sh" > "$out/executors/posix-closure.tsv"
sh "$root/bin/sqlite-validator.sh" > "$out/executors/sqlite-validation.tsv"
sh "$root/bin/posix-validator.sh" > "$out/executors/posix-validation.tsv"
sh "$root/bin/sqlite-negation.sh" > "$out/executors/sqlite-negation.tsv"
sh "$root/bin/posix-negation.sh" > "$out/executors/posix-negation.tsv"
if test "${MUTANT:-}" = EA11; then
  sed 's/mutual-negative\tdefinition\trejected/mutual-negative\tdefinition\taccepted/' "$out/executors/posix-negation.tsv" > "$out/m"
  mv "$out/m" "$out/executors/posix-negation.tsv"
fi
cut -f1-4 "$out/executors/sqlite-closure.tsv" > "$out/executors/sqlite-closure-semantic.tsv"
cut -f1-4 "$out/executors/posix-closure.tsv" > "$out/executors/posix-closure-semantic.tsv"
cut -f1-3,5 "$out/executors/sqlite-validation.tsv" > "$out/executors/sqlite-validation-set.tsv"
cut -f1-3,5 "$out/executors/posix-validation.tsv" > "$out/executors/posix-validation-set.tsv"
cut -f1,4 "$out/executors/sqlite-validation.tsv" > "$out/executors/sqlite-reason-token.tsv"
cut -f1,4 "$out/executors/posix-validation.tsv" > "$out/executors/posix-reason-token.tsv"
{
  if cmp -s "$out/executors/sqlite-closure-semantic.tsv" "$out/executors/posix-closure-semantic.tsv"; then printf 'closure-relation\tmatch\n'; else printf 'closure-relation\tmismatch\n'; fi
  if cmp -s "$out/executors/sqlite-validation-set.tsv" "$out/executors/posix-validation-set.tsv"; then printf 'validation-set\tmatch\n'; else printf 'validation-set\tmismatch\n'; fi
  if cmp -s "$out/executors/sqlite-reason-token.tsv" "$out/executors/posix-reason-token.tsv"; then printf 'reason-token\tmatch\n'; else printf 'reason-token\tmismatch\n'; fi
  if cmp -s "$out/executors/sqlite-negation.tsv" "$out/executors/posix-negation.tsv"; then printf 'negation-verdict\tmatch\n'; else printf 'negation-verdict\tmismatch\n'; fi
} | LC_ALL=C sort > "$out/reports/e130-equivalence.tsv"
sh "$root/bin/e131-list-pressure.sh" | LC_ALL=C sort > "$out/reports/e131-list-pressure.tsv"
case ${MUTANT:-} in
  '') ;;
  EA1|EA2) printf 'mutant\tsemantic\t0\tcandidate\n' >> "$out/reports/e125-registry.tsv" ;;
  EA3|EA4) printf 'cycle\trelation\ta\toutside-domain\tmutant\n' >> "$out/reports/e127-closure.tsv" ;;
  EA5) sed 's/FalseExplicit/FalseByAbsence/' "$out/reports/e128-negation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e128-negation.tsv" ;;
  EA6) sed 's/Unavailable/FalseByAbsence/' "$out/reports/e128-negation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e128-negation.tsv" ;;
  EA7) sed 's/mutual-negative\tdefinition\trejected/mutual-negative\tdefinition\taccepted/' "$out/reports/e128-negation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e128-negation.tsv" ;;
  EA11) : ;;
  EA8) sed 's/UNSUPPORTED_SEMANTICS/ACCEPTED/' "$out/reports/e129-validation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e129-validation.tsv" ;;
  EA9) sed 's/unknown-schema\tStored\tretained/unknown-schema\tPrepared\taccepted/' "$out/reports/e129-validation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e129-validation.tsv" ;;
  EA10) sed 's/malformed\tStored\trejected\tDECODE_FAILED\t0/malformed\tStored\trejected\tDECODE_FAILED\t1/' "$out/reports/e129-validation.tsv" > "$out/m"; mv "$out/m" "$out/reports/e129-validation.tsv" ;;
  EA12) sed 's/order\tno-list\tcollision/order\tno-list\tdistinct/' "$out/reports/e131-list-pressure.tsv" > "$out/m"; mv "$out/m" "$out/reports/e131-list-pressure.tsv" ;;
  EA13) sed 's/divergent-sequences-merge-unresolved/auto-merged/' "$out/reports/e131-list-pressure.tsv" > "$out/m"; mv "$out/m" "$out/reports/e131-list-pressure.tsv" ;;
  EA14) sed 's/provenance\tsequence-graph\tdistinct/provenance\tsequence-graph\tcollision/' "$out/reports/e131-list-pressure.tsv" > "$out/m"; mv "$out/m" "$out/reports/e131-list-pressure.tsv" ;;
  EA15) printf 'decision\ttyped-sequence\trecommended\n' >> "$out/reports/e131-list-pressure.tsv" ;;
  *) exit 64 ;;
esac
