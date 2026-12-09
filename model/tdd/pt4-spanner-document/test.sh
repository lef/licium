#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)

for language in ja en
do
    document=$root/../docs/pair-tuple-spanner-candidate-mapping.$language.md
    test -f "$document"
    grep -F 'unverified candidate mapping' "$document" >/dev/null
    grep -F '## Pair Candidate' "$document" >/dev/null
    grep -F '## Tuple Candidate' "$document" >/dev/null
    grep -F '### Primary key' "$document" >/dev/null
    grep -F '### Secondary indexes' "$document" >/dev/null
    grep -F '## Transaction Boundary' "$document" >/dev/null
    grep -F 'Hotspot risk' "$document" >/dev/null
    grep -F 'https://docs.cloud.google.com/spanner/docs/transactions' "$document" >/dev/null
    grep -F 'https://docs.cloud.google.com/spanner/docs/schema-design' "$document" >/dev/null
done

echo "1 pt4-spanner document gate passed"
