#!/bin/sh
# Tier: 3
# Role: fixture-field sensitivity verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e178-sensitivity.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"

run_pair() {
  name=$1
  fixture_dir=$2
  LICIUM_FIXTURE_DIR=$fixture_dir "$c/bin/evaluate-posix.sh" "$work/$name-posix" >/dev/null
  LICIUM_FIXTURE_DIR=$fixture_dir "$c/bin/evaluate-sqlite.sh" "$work/$name-sqlite" >/dev/null
}

cp -R "$c/fixtures" "$work/candidate"
sed -i 's/delivery-b\tocc-b\tobject-x\tbytes-b/delivery-b\tocc-b\tobject-x\tbytes-a/' "$work/candidate/deliveries.tsv"
run_pair candidate "$work/candidate"
awk -F '\t' '$1=="multivalue-substrate"&&$2==1&&$3==1&&$4==0{ok=1}END{exit !ok}' "$work/candidate-posix/model-comparison.tsv"
cmp "$work/candidate-posix/model-comparison.tsv" "$work/candidate-sqlite/model-comparison.tsv"

cp -R "$c/fixtures" "$work/publication"
sed -i 's/resolution-published\tpublication-resolution\troot-resolution\tdomain-main\t1/resolution-published\tpublication-resolution\troot-resolution\tdomain-main\t0/' "$work/publication/publications.tsv"
run_pair publication "$work/publication"
awk -F '\t' '$1=="resolution-published"&&$2==2&&$4=="OBJECT_IDENTITY_COLLISION"{ok=1}END{exit !ok}' "$work/publication-posix/headset.tsv"
cmp "$work/publication-posix/headset.tsv" "$work/publication-sqlite/headset.tsv"

cp -R "$c/fixtures" "$work/source"
sed -i 's/	1	lef$/	1	mallory/' "$work/source/evaluation-source.tsv"
run_pair source "$work/source"
awk -F '\t' '$1=="RT00"&&$5=="identity-view-mallory"{a=1}$1=="RT09"&&$5=="identity-view-mallory"{b=1}END{exit !(a&&b)}' "$work/source-posix/result-transport.tsv"
cmp "$work/source-posix/result-transport.tsv" "$work/source-sqlite/result-transport.tsv"

cp -R "$c/fixtures" "$work/transaction"
sed -i 's/TX00\tincoming\tobject-x\tbytes-b/TX00\tincoming\tobject-x\tbytes-a/' "$work/transaction/transactions.tsv"
run_pair transaction "$work/transaction"
awk -F '\t' '$1=="TX00"&&$2=="APPLIED"&&$5==0{ok=1}END{exit !ok}' "$work/transaction-posix/atomicity.tsv"
cmp "$work/transaction-posix/atomicity.tsv" "$work/transaction-sqlite/atomicity.tsv"

printf '%s\n' 'E178_E184_SENSITIVITY_VALID corruptions=4 evaluators=2'
