#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/.." && pwd); e=$root/experiments/e56-object-evidence-separation
exec "$root/identity-evaluation/run-sqlite-relations.sh" "$e/source.sql" -- \
 e56-object-separation "$e/evaluate-object-separation.sql" "$e/expected-object-separation.tsv" \
 e56-publication-attestations "$e/evaluate-publication-attestations.sql" "$e/expected-publication-attestations.tsv" \
 e56-verification-observations "$e/evaluate-verification-observations.sql" "$e/expected-verification-observations.tsv" \
 e56-binding-dispositions "$e/evaluate-binding-dispositions.sql" "$e/expected-binding-dispositions.tsv" \
 e56-trust-dispositions "$e/evaluate-trust-dispositions.sql" "$e/expected-trust-dispositions.tsv" \
 e56-resigning-identity "$e/evaluate-resigning-identity.sql" "$e/expected-resigning-identity.tsv"
