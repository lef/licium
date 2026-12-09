#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: kill the exact E132-E139 adversarial mutant registry
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd); a=$root/adversarial
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$a/generators/gen-closure-variants.sh" cases >"$tmp/gcases"; sh "$a/generators/gen-closure-variants.sh" edges >"$tmp/gedges"
awk '1' "$a/fixtures/negation-cases.tsv" "$a/fixtures/negation-extra-cases.tsv" >"$tmp/ncases"
awk '1' "$a/fixtures/negation-edges.tsv" "$a/fixtures/negation-extra-edges.tsv" >"$tmp/nedges"
mark(){ printf '%s\t%s\n' "$1" "$2" >>"$tmp/markers"; }

MUTANT=EV1 sh "$a/bin/posix-validator.sh" "$a/fixtures/validator-cases.tsv" >"$tmp/m"; awk -F '\t' '$1~/^v-ok-invalid-sem-v2-/&&$2=="WellFormed"{ok=1}END{exit !ok}' "$tmp/m"; mark EV1 EV1_STAGE_DOMINANCE
MUTANT=EV2 sh "$a/bin/sqlite-validator.sh" "$a/fixtures/validator-cases.tsv" >"$tmp/m"; awk -F '\t' '$1~/^v-malformed-/&&$2=="Decoded"{ok=1}END{exit !ok}' "$tmp/m"; mark EV2 EV2_MALFORMED_ADVANCED
MUTANT=EV3 sh "$a/bin/posix-validator.sh" "$a/fixtures/validator-cases.tsv" >"$tmp/m"; awk -F '\t' '$1~/^v-unknown-/&&$3=="accepted"&&$5==1{ok=1}END{exit !ok}' "$tmp/m"; mark EV3 EV3_UNKNOWN_EXECUTABLE
MUTANT=EV4 sh "$a/bin/sqlite-validator.sh" "$a/fixtures/validator-cases.tsv" >"$tmp/m"; grep -F 'v-ok-ok-sem-v1-select-no-1-no' "$tmp/m" | grep -F 'accepted' >/dev/null; mark EV4 EV4_REFERENCE_ACCEPTED
MUTANT=EV5 sh "$a/bin/posix-negation.sh" "$tmp/ncases" "$tmp/nedges" >"$tmp/m"; grep -Fx 'n-2000	accepted	ACCEPTED' "$tmp/m" >/dev/null; mark EV5 EV5_NEGATIVE_SELF_ACCEPTED
MUTANT=EV6 sh "$a/bin/sqlite-negation.sh" "$tmp/ncases" "$tmp/nedges" >"$tmp/m"; grep -Fx 'n-0220	accepted	ACCEPTED' "$tmp/m" >/dev/null; mark EV6 EV6_NEGATIVE_MUTUAL_ACCEPTED
MUTANT=EV7 sh "$a/bin/posix-negation.sh" "$tmp/ncases" "$tmp/nedges" >"$tmp/m"; grep -Fx 'a-01	rejected	NEGATIVE_CYCLE' "$tmp/m" >/dev/null; mark EV7 EV7_ACYCLIC_NEGATIVE_REJECTED
MUTANT=EV8 sh "$a/bin/sqlite-negation.sh" "$tmp/ncases" "$tmp/nedges" >"$tmp/m"; grep -Fx 'c-NPP	accepted	ACCEPTED' "$tmp/m" >/dev/null; mark EV8 EV8_POLARITY_IGNORED
MUTANT=EV9 sh "$a/bin/posix-closure.sh" "$a/fixtures/resource-cases.tsv" "$a/fixtures/resource-edges.tsv" >"$tmp/m"; awk -F '\t' '$1~/\-8$/&&$2=="status"&&$4=="resource-limit"{ok=1}END{exit !ok}' "$tmp/m"; mark EV9 EV9_LIMIT_INCLUSIVE_WRONG
MUTANT=EV10 sh "$a/bin/sqlite-closure.sh" "$a/fixtures/resource-cases.tsv" "$a/fixtures/resource-edges.tsv" >"$tmp/m"; awk -F '\t' '$1~/\-9$/&&$2=="relation"{ok=1}END{exit !ok}' "$tmp/m"; mark EV10 EV10_PARTIAL_RESOURCE_RESULT
MUTANT=EV11 sh "$a/bin/posix-closure.sh" "$tmp/gcases" "$tmp/gedges" >"$tmp/m"; ! grep -Fx 'g-03-rev	relation	a	c' "$tmp/m" >/dev/null; mark EV11 EV11_ORDER_DEPENDENT
MUTANT=EV12 sh "$a/bin/sqlite-closure.sh" "$tmp/gcases" "$tmp/gedges" >"$tmp/m"; sh "$a/oracles/closure-warshall.sh" "$tmp/gcases" "$tmp/gedges" >"$tmp/o"; awk '$1=="g-13-pbca"' "$tmp/m" >"$tmp/m1"; awk '$1=="g-13-pbca"' "$tmp/o" >"$tmp/o1"; ! cmp "$tmp/m1" "$tmp/o1" >/dev/null; mark EV12 EV12_ALPHA_DEPENDENT
MUTANT=EV13 sh "$a/bin/posix-closure.sh" "$tmp/gcases" "$tmp/gedges" >"$tmp/m"; grep -Fx 'g-01	relation	a	outside' "$tmp/m" >/dev/null; mark EV13 EV13_ACTIVE_DOMAIN_LEAK
MUTANT=EV14 sh "$a/bin/posix-closure.sh" "$tmp/gcases" "$tmp/gedges" >"$tmp/m"; grep -Fx 'g-03-dup-0	relation	c	a' "$tmp/m" >/dev/null; mark EV14 EV14_DUPLICATE_CHANGED_SET
MUTANT=EV15 sh "$a/bin/posix-truth.sh" "$root/fixtures/truth-cases.tsv" >"$tmp/m"; grep -Fx 'absent-incomplete	truth	FalseByAbsence	COMPLETE_ABSENCE' "$tmp/m" >/dev/null; mark EV15 EV15_UNAVAILABLE_COLLAPSED
MUTANT=EV16 sh "$a/bin/sqlite-validator.sh" "$a/fixtures/validator-cases.tsv" >"$tmp/m"; grep -Fx 'v-ok-ok-sem-v1-unsupported-no-1-yes	Validated	accepted	ACCEPTED	1' "$tmp/m" >/dev/null; mark EV16 EV16_CAPABILITY_ACCEPTED
MUTANT=EV17 sh "$a/bin/posix-receipt.sh" "$a" eligibility >"$tmp/m"; grep -Fx 'q10	eligible	ACCEPTED' "$tmp/m" >/dev/null; mark EV17 EV17_RECEIPT_GRANTED_AUTHORITY
MUTANT=EV18 sh "$a/bin/sqlite-receipt.sh" "$a" eligibility >"$tmp/m"; grep -Fx 'q05	eligible	ACCEPTED' "$tmp/m" >/dev/null; mark EV18 EV18_DEFINITION_REUSE
MUTANT=EV19 sh "$a/bin/posix-receipt.sh" "$a" eligibility >"$tmp/m"; grep -Fx 'q06	eligible	ACCEPTED' "$tmp/m" >/dev/null; grep -Fx 'q07	eligible	ACCEPTED' "$tmp/m" >/dev/null; mark EV19 EV19_REVISION_REUSE
MUTANT=EV20 sh "$a/bin/sqlite-receipt.sh" "$a" eligibility >"$tmp/m"; grep -Fx 'q08	eligible	ACCEPTED' "$tmp/m" >/dev/null; grep -Fx 'q09	eligible	ACCEPTED' "$tmp/m" >/dev/null; mark EV20 EV20_SHAPE_CAPABILITY_IGNORED
cmp "$a/expected/e139-markers.tsv" "$tmp/markers"
awk '{print $2}' "$tmp/markers"
printf 'E132_E139_SELF_TEST_VALID\n'
