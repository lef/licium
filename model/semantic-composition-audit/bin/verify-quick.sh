#!/bin/sh
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
work=$(mktemp -d /tmp/licium-e170-quick.XXXXXX)
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$c/bin/evaluate-posix.sh" "$work/posix"
"$c/bin/evaluate-sqlite.sh" "$work/sqlite"
. "$c/bin/assert.sh"
for n in pin-compatibility.tsv repository-transactions.tsv object-merge.tsv repository-law-domain.tsv root-head-boundary.tsv archive-replay.tsv archive-isolation.tsv archive-decoy-observation.tsv audit-dispositions.tsv history-identity.tsv repository-laws.tsv composition-counterexamples.tsv; do
  assert_file "$c/expected/$n" "$work/posix/$n" "$n.posix"
  assert_file "$c/expected/$n" "$work/sqlite/$n" "$n.sqlite"
  assert_file "$work/posix/$n" "$work/sqlite/$n" "$n.parity"
done
"$c/bin/verify-decision-paths.sh" "$work/posix"
"$c/bin/verify-sensitivity.sh"
"$c/bin/verify-mutations.sh"
"$c/bin/verify-audit.sh"
"$c/bin/verify-preservation.sh"
printf 'E170_E177_QUICK_VALID\n'
