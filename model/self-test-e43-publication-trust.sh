#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e43-publication-trust
runner=$root/publication-view/run-sqlite-relations.sh
negative=$root/publication-view/assert-negative-relation.sh

"$negative" \
    e43-negative-store-equals-trust \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-store-equals-trust.sql" \
    "$experiment/expected-accepted-publications.tsv"

"$negative" \
    e43-negative-drop-attestation-first \
    "$runner" \
    "$experiment/source.sql" \
    "$experiment/evaluate-negative-drop-attestation-first.sql" \
    "$experiment/expected-accepted-publications.tsv"

echo '2 e43 negative identities passed'

