#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); e=$root/experiments/e57-rotation-continuity; r=$root/identity-evaluation/run-sqlite-relations.sh; n=$root/publication-view/assert-negative-relation.sh
"$n" E57_LATEST_BINDING_WINS "$r" "$e/source.sql" "$e/evaluate-negative-latest-binding-wins.sql" "$e/expected-rotation-candidates.tsv"
"$n" E57_ROTATION_DELETES_OLD "$r" "$e/source.sql" "$e/evaluate-negative-rotation-deletes-old.sql" "$e/expected-historical-rotation-results.tsv"
"$n" E57_DELIVERY_ORDER_IS_AUTHORITY "$r" "$e/source.sql" "$e/evaluate-negative-delivery-order-authority.sql" "$e/expected-delivery-order-equivalence.tsv"
"$n" E57_OVERLAP_LWW "$r" "$e/source.sql" "$e/evaluate-negative-overlap-lww.sql" "$e/expected-binding-applicability.tsv"
"$n" E57_STORED_ROTATION_ACCEPTED "$r" "$e/source.sql" "$e/evaluate-negative-stored-rotation-accepted.sql" "$e/expected-rotation-evaluations.tsv"
echo '5 e57 negative identities passed'
