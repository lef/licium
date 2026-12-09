#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
decision=$root/DECISION-PAIR-TUPLE.md

if ! test -f "$decision"
then
    echo "not ok pt5-decision-record: decision document missing" >&2
    exit 1
fi

required_patterns='^# Pair／Tuple Decision Record$
^## Selected Disposition$
^## Symmetric Candidate Evaluation$
^### A\. Canonical Pair$
^### B\. Canonical Tuple$
^### C1\. Layered Hybrid — Pair Kernel$
^### C2\. Layered Hybrid — Tuple Kernel$
^### D\. Neither$
^## Surviving Invariants$
^## Falsified Assumptions$
^## Backend-specific Observations$
^## Unresolved Questions$
^## Implementation Consequence$
^## Rust Type Plan Boundary$
^## Falsification Conditions$
^## References$'

printf '%s\n' "$required_patterns" |
while IFS= read -r pattern
do
    if ! grep -E "$pattern" "$decision" >/dev/null
    then
        echo "not ok pt5-decision-record: missing section $pattern" >&2
        exit 1
    fi
done

test "$(grep -c '^Selected: ' "$decision")" -eq 1
grep -F 'Selected: C1 — Layered Hybrid, Pair Kernel / Tuple assertion contract (provisional)' "$decision" >/dev/null
grep -F 'BDB' "$decision" >/dev/null
grep -F 'unverified adapter candidate' "$decision" >/dev/null
grep -F 'PT1' "$decision" >/dev/null
grep -F 'PT2' "$decision" >/dev/null
grep -F 'PT3' "$decision" >/dev/null
grep -F 'PT4' "$decision" >/dev/null

echo "1 pt5-decision-record artifact check passed"
