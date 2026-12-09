#!/bin/sh
# Corrupt authoritative inputs in one disposable corpus and prove that both
# independent evaluators expose every change instead of reproducing frozen rows.
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
work=$(mktemp -d /tmp/licium-e170-sensitivity.XXXXXX)
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work/model"
cp -R "$c" "$work/model/semantic-composition-audit"
m=$work/model/semantic-composition-audit

sed -i 's/post-merge-result-a\ta>c;b>a;c>b/post-merge-result-a\ta>c;b>a;c>x/' "$m/fixtures/archive-objects.tsv"
sed -i 's/ctx-soc\trelationship\toperator\trole\tadmin/ctx-soc\trelationship\tguardian\trole\tadmin/' "$m/fixtures/context-rules.tsv"
sed -i 's/0\tobject-a\tbytes-a/0\tobject-a\tbytes-corrupt/' "$m/fixtures/repository-law-objects.tsv"
sed -i 's/OM00\tincoming\tobject-b\tbytes-b/OM00\tincoming\tobject-a\tbytes-b/' "$m/fixtures/object-merge.tsv"

"$m/bin/evaluate-posix.sh" "$work/posix" >/dev/null
"$m/bin/evaluate-sqlite.sh" "$work/sqlite" >/dev/null

for evaluator in posix sqlite; do
  grep -q '^AR00[[:space:]]ARCHIVE_CLOSURE_MISMATCH[[:space:]]0[[:space:]]0[[:space:]]0$' "$work/$evaluator/archive-replay.tsv"
  grep -q '^CX05[[:space:]].*[[:space:]]role:admin[[:space:]]result-union-not-adopted$' "$work/$evaluator/composition-counterexamples.tsv"
  grep -q '^0[[:space:]]object-a[[:space:]]bytes-corrupt$' "$work/$evaluator/repository-law-domain.tsv"
  grep -q '^OM00[[:space:]]rejected[[:space:]]OBJECT_IDENTITY_COLLISION' "$work/$evaluator/object-merge.tsv"
  if cmp -s "$c/expected/archive-replay.tsv" "$work/$evaluator/archive-replay.tsv"; then exit 1; fi
  if cmp -s "$c/expected/composition-counterexamples.tsv" "$work/$evaluator/composition-counterexamples.tsv"; then exit 1; fi
  if cmp -s "$c/expected/repository-law-domain.tsv" "$work/$evaluator/repository-law-domain.tsv"; then exit 1; fi
  if cmp -s "$c/expected/object-merge.tsv" "$work/$evaluator/object-merge.tsv"; then exit 1; fi
done

for report in archive-replay.tsv composition-counterexamples.tsv repository-law-domain.tsv object-merge.tsv repository-laws.tsv; do
  cmp "$work/posix/$report" "$work/sqlite/$report" >/dev/null
done

printf 'E170_E177_SENSITIVITY_VALID corruptions=4 evaluators=2\n'
