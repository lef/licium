#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e62-executor-capability
tmp=${TMPDIR:-/tmp}/licium-e62-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15
mkdir "$tmp"
run(){ name=$1; evaluator=$2; expected=$3; { cat "$e/source.sql"; cat "$e/harness.sql"; cat "$e/$evaluator"; } | sqlite3 -batch -noheader -tabs :memory: > "$tmp/actual.tsv"; if diff -u "$e/$expected" "$tmp/actual.tsv"; then echo "ok $name"; else echo "not ok $name (output mismatch)" >&2; exit 1; fi; }
run e62-definition-requirements evaluate-definition-requirements.sql expected-definition-requirements.tsv
run e62-fixed-handler-inventory evaluate-fixed-handler-inventory.sql expected-fixed-handler-inventory.tsv
run e62-capability-observations evaluate-capability-observations.sql expected-capability-observations.tsv
run e62-requirement-resolution evaluate-requirement-resolution.sql expected-requirement-resolution.tsv
run e62-definition-results evaluate-definition-results.sql expected-definition-results.tsv
run e62-physical-description-separation evaluate-physical-description-separation.sql expected-physical-description-separation.tsv
echo '6 relations passed'
