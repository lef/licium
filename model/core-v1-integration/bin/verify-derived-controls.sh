#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: falsify actual provenance, merge-choice, and causal-link derivations at their decision sites
# Globals: none
# Arguments: none
# Outputs: three dedicated observation markers and one aggregate marker
# Returns: zero only when every targeted control reaches its exact illegal field observation
# State Effects: creates and removes three fresh synchronized scenario trees
# Idempotency: repeated runs use fresh state and produce the same marker relation
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-derived-controls.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
actual="$work/markers.tsv"

CORE_V1_H2_CONTROL=occurrence-collapse sh "$root/bin/run-scenario.sh" synchronized "$work/occurrence"
awk -F '\t' '
    $1=="source-occurrences"&&$2==1{source=1}
    $1=="provenance-links"&&$2==2{links=1}
    END{exit !(source&&links)}
' "$work/occurrence/reports/source-provenance.tsv"
printf 'H2_OCCURRENCE_COLLAPSE_OBSERVED\n' >>"$actual"

CORE_V1_H2_CONTROL=wrong-merge-choice sh "$root/bin/run-scenario.sh" synchronized "$work/choice"
awk -F '\t' '$1=="result-merge"&&$5=="en"&&$6=="complete"{ok=1}END{exit !ok}' "$work/choice/state/A/local/results.tsv"
awk -F '\t' '$1=="effect-merge"&&$2=="assoc-language-en"{ok=1}END{exit !ok}' "$work/choice/reports/causal-path.tsv"
printf 'H2_WRONG_MERGE_CHOICE_OBSERVED\n' >>"$actual"

CORE_V1_H2_CONTROL=wrong-causal-link sh "$root/bin/run-scenario.sh" synchronized "$work/causal"
awk -F '\t' '$1=="observation-merge"&&$4=="used-result"&&$5=="result-right"{ok=1}END{exit !ok}' "$work/causal/state/causal.tsv"
awk -F '\t' '$1=="effect-merge"&&$3=="result-right"{ok=1}END{exit !ok}' "$work/causal/reports/causal-path.tsv"
printf 'H2_WRONG_CAUSAL_LINK_OBSERVED\n' >>"$actual"

sh "$root/bin/assert.sh" "$actual" "$root/expected/derived-control-markers.tsv"
printf 'CORE_V1_DERIVED_CONTROLS_VALID\tcontrols=3\n'
