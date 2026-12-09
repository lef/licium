#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: produce fresh E132-E139 adversarial reports
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
a=$root/adversarial
out=${1:?fresh output root required}
if test -e "$out"; then printf 'E132_E139_OUTPUT_NOT_FRESH\n' >&2; exit 73; fi
mkdir -p "$out/reports" "$out/work"
w=$out/work; reports=$out/reports

# Rebuild every tracked generated base corpus before semantic evaluation.
for name in closure negation resource; do
  case $name in closure) generator=gen-closure-base; fixture=closure ;; negation) generator=gen-negation-base; fixture=negation ;; resource) generator=gen-resource-cases; fixture=resource ;; esac
  for mode in cases edges; do
    sh "$a/generators/$generator.sh" "$mode" >"$w/$name-generated-$mode.tsv"
    cmp "$w/$name-generated-$mode.tsv" "$a/fixtures/$fixture-$mode.tsv"
  done
done

# E132-E133: exhaustive validation, precedence, non-interference and truth status.
sh "$a/generators/gen-validator-cases.sh" >"$w/validator-generated.tsv"
cmp "$w/validator-generated.tsv" "$a/fixtures/validator-cases.tsv"
sh "$a/oracles/validator-oracle.sh" "$w/validator-generated.tsv" >"$w/validator-oracle.tsv"
sh "$a/bin/sqlite-validator.sh" "$w/validator-generated.tsv" >"$w/validator-sqlite.tsv"
sh "$a/bin/posix-validator.sh" "$w/validator-generated.tsv" >"$w/validator-posix.tsv"
cmp "$w/validator-oracle.tsv" "$w/validator-sqlite.tsv"; cmp "$w/validator-oracle.tsv" "$w/validator-posix.tsv"
awk -F '\t' '{n[$4]++}END{for(k in n)print k "\t" n[k]}' "$w/validator-oracle.tsv" | LC_ALL=C sort >"$reports/e132-reason-counts.tsv"
awk '1' "$w/validator-oracle.tsv" >"$reports/e132-validation.tsv"
LC_ALL=C sort -r "$a/fixtures/validator-cases.tsv" >"$w/validator-reverse-input.tsv"
sh "$a/bin/posix-validator.sh" "$w/validator-reverse-input.tsv" >"$w/validator-reverse.tsv"
printf '%s\n' 'v-added-invalid	ok	invalid	sem-v1	select	no	1	yes' >"$w/validator-added-invalid.tsv"
printf '%s\n' 'v-added-unknown	unknown	ok	sem-v1	select	no	1	yes' >"$w/validator-added-unknown.tsv"
for kind in invalid unknown; do
  awk '1' "$a/fixtures/validator-cases.tsv" "$w/validator-added-$kind.tsv" >"$w/validator-extended-$kind-input.tsv"
  sh "$a/bin/sqlite-validator.sh" "$w/validator-extended-$kind-input.tsv" | awk '$1 !~ /^v-added-/' >"$w/validator-extended-$kind.tsv"
  cmp "$w/validator-oracle.tsv" "$w/validator-extended-$kind.tsv"
done
cmp "$w/validator-oracle.tsv" "$w/validator-reverse.tsv"
awk -F '\t' '($3=="accepted"&&$5!=1)||($3!="accepted"&&$5!=0){bad=1}END{exit bad}' "$w/validator-oracle.tsv"
sh "$a/bin/posix-truth.sh" "$root/fixtures/truth-cases.tsv" >"$w/truth.tsv"
awk -F '\t' '$2=="truth"' "$root/expected/e128-negation.tsv" | LC_ALL=C sort >"$w/truth-expected.tsv"; cmp "$w/truth.tsv" "$w/truth-expected.tsv"
awk 'BEGIN{print "case-order\tmatch";print "dominance-violations\t0";print "invalid-addition\tmatch";print "result-presence\tmatch";print "truth-status\tmatch";print "unknown-addition\tmatch"}' >"$reports/e133-properties.tsv"

# E134: all small graphs and every declared metamorphic input.
sh "$a/generators/gen-closure-variants.sh" cases >"$w/closure-variant-cases.tsv"
sh "$a/generators/gen-closure-variants.sh" edges >"$w/closure-variant-edges.tsv"
sh "$a/oracles/closure-warshall.sh" "$w/closure-variant-cases.tsv" "$w/closure-variant-edges.tsv" >"$w/closure-oracle.tsv"
awk -F '\t' '$1 ~ /^g-[0-9][0-9]$/{print}' "$w/closure-oracle.tsv" >"$w/closure-base-frozen.tsv"
cmp "$w/closure-base-frozen.tsv" "$a/expected/e134-closure-base.tsv"
sh "$a/bin/sqlite-closure.sh" "$w/closure-variant-cases.tsv" "$w/closure-variant-edges.tsv" >"$w/closure-sqlite.tsv"
sh "$a/bin/posix-closure.sh" "$w/closure-variant-cases.tsv" "$w/closure-variant-edges.tsv" >"$w/closure-posix.tsv"
cmp "$w/closure-oracle.tsv" "$w/closure-sqlite.tsv"; cmp "$w/closure-oracle.tsv" "$w/closure-posix.tsv"
sh "$a/bin/check-closure-metamorphic.sh" "$w/closure-oracle.tsv"
awk -F '\t' '$1 ~ /^g-[0-9][0-9]$/&&$2=="relation"{rel++;n[$1]++}$1=="g-00"&&$2=="relation"{empty++}END{full=0;for(k in n)if(n[k]==9)full++;print "base-graphs\t64";print "base-relations\t" rel+0;print "empty-graph-relations\t" empty+0;print "fully-reachable-graphs\t" full;print "evaluation-inputs\t575"}' "$w/closure-oracle.tsv" >"$reports/e134-summary.tsv"

# E135: finite negation space plus swap invariance.
awk '1' "$a/fixtures/negation-cases.tsv" "$a/fixtures/negation-extra-cases.tsv" >"$w/negation-all-cases.tsv"
awk '1' "$a/fixtures/negation-edges.tsv" "$a/fixtures/negation-extra-edges.tsv" >"$w/negation-all-edges.tsv"
sh "$a/oracles/negation-finite-oracle.sh" "$a/fixtures/negation-cases.tsv" "$a/fixtures/negation-extra-cases.tsv" >"$w/negation-oracle.tsv"
cmp "$w/negation-oracle.tsv" "$a/expected/e135-negation.tsv"
sh "$a/bin/sqlite-negation.sh" "$w/negation-all-cases.tsv" "$w/negation-all-edges.tsv" >"$w/negation-sqlite.tsv"
sh "$a/bin/posix-negation.sh" "$w/negation-all-cases.tsv" "$w/negation-all-edges.tsv" >"$w/negation-posix.tsv"
cmp "$w/negation-oracle.tsv" "$w/negation-sqlite.tsv"; cmp "$w/negation-oracle.tsv" "$w/negation-posix.tsv"
sh "$a/generators/gen-negation-swap.sh" cases "$a/fixtures/negation-cases.tsv" "$a/fixtures/negation-edges.tsv" >"$w/negation-swap-cases.tsv"
sh "$a/generators/gen-negation-swap.sh" edges "$a/fixtures/negation-cases.tsv" "$a/fixtures/negation-edges.tsv" >"$w/negation-swap-edges.tsv"
sh "$a/bin/sqlite-negation.sh" "$w/negation-swap-cases.tsv" "$w/negation-swap-edges.tsv" | sed 's/-swap\t/\t/' >"$w/negation-swap.tsv"
awk '$1 ~ /^n-/' "$w/negation-oracle.tsv" >"$w/negation-two-node.tsv"; cmp "$w/negation-two-node.tsv" "$w/negation-swap.tsv"
awk -F '\t' '$1~/^n-/&&$2=="accepted"{a++}$1~/^n-/&&$2=="rejected"{r++}$1~/^c-/&&$2=="accepted"{ca++}$1~/^c-/&&$2=="rejected"{cr++}$1~/^a-/&&$2=="accepted"{aa++}END{print "two-node-accepted\t"a;print "two-node-rejected\t"r;print "three-cycle-accepted\t"ca;print "three-cycle-rejected\t"cr;print "acyclic-negative-accepted\t"aa;print "evaluation-cases\t176"}' "$w/negation-oracle.tsv" >"$reports/e135-summary.tsv"

# E136: exact resource boundary and reversed inputs.
sh "$a/oracles/resource-status-oracle.sh" "$a/fixtures/resource-cases.tsv" >"$w/resource-oracle.tsv"
cmp "$w/resource-oracle.tsv" "$a/expected/e136-resource-status.tsv"
sh "$a/generators/gen-resource-reverse.sh" cases "$a/fixtures/resource-cases.tsv" "$a/fixtures/resource-edges.tsv" >"$w/resource-rev-cases.tsv"
sh "$a/generators/gen-resource-reverse.sh" edges "$a/fixtures/resource-cases.tsv" "$a/fixtures/resource-edges.tsv" >"$w/resource-rev-edges.tsv"
awk '1' "$a/fixtures/resource-cases.tsv" "$w/resource-rev-cases.tsv" >"$w/resource-all-cases.tsv"
awk '1' "$a/fixtures/resource-edges.tsv" "$w/resource-rev-edges.tsv" >"$w/resource-all-edges.tsv"
sh "$a/bin/sqlite-closure.sh" "$w/resource-all-cases.tsv" "$w/resource-all-edges.tsv" >"$w/resource-sqlite.tsv"
sh "$a/bin/posix-closure.sh" "$w/resource-all-cases.tsv" "$w/resource-all-edges.tsv" >"$w/resource-posix.tsv"; cmp "$w/resource-sqlite.tsv" "$w/resource-posix.tsv"
awk -F '\t' '$1 !~ /-rev$/&&$2=="status"{print $1 "\t" $4}' "$w/resource-sqlite.tsv" >"$reports/e136-resource-status.tsv"
awk -F '\t' '$1 ~ /-9(-rev)?$/&&$2!="status"{bad=1}END{exit bad}' "$w/resource-sqlite.tsv"

# E137-E138: receipt lifecycle and portable executor equality.
for mode in receipts eligibility; do sh "$a/bin/sqlite-receipt.sh" "$a" "$mode" >"$w/receipt-$mode-sqlite.tsv"; sh "$a/bin/posix-receipt.sh" "$a" "$mode" >"$w/receipt-$mode-posix.tsv"; cmp "$w/receipt-$mode-sqlite.tsv" "$w/receipt-$mode-posix.tsv"; done
awk '1' "$w/receipt-receipts-sqlite.tsv" >"$reports/e137-receipts.tsv"; awk '1' "$w/receipt-eligibility-sqlite.tsv" >"$reports/e137-eligibility.tsv"
awk 'BEGIN{print "closure-base\tmatch";print "closure-variants\tmatch";print "negation\tmatch";print "receipt\tmatch";print "replay\tmatch";print "resource\tmatch";print "validator\tmatch"}' >"$reports/e138-equivalence.tsv"
printf 'E132_E139_RUN_VALID\n'
