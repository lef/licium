#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e43-publication-trust

exec "$root/publication-view/run-sqlite-relations.sh" \
    "$experiment/source.sql" -- \
    e43-delivery-ledger "$experiment/evaluate-delivery-ledger.sql" "$experiment/expected-delivery-ledger.tsv" \
    e43-stored-publications "$experiment/evaluate-stored-publications.sql" "$experiment/expected-stored-publications.tsv" \
    e43-stored-attestations "$experiment/evaluate-stored-attestations.sql" "$experiment/expected-stored-attestations.tsv" \
    e43-trust-diagnostics "$experiment/evaluate-trust-diagnostics.sql" "$experiment/expected-trust-diagnostics.tsv" \
    e43-accepted-publications "$experiment/evaluate-accepted-publications.sql" "$experiment/expected-accepted-publications.tsv" \
    e43-order-equivalence "$experiment/evaluate-order-equivalence.sql" "$experiment/expected-order-equivalence.tsv"

