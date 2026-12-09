#!/bin/sh
# Retains one intact run and two one-row mutations; malformed input must fail closed.
set -eu
trace=${1:?usage: sh check-trace.sh TRACE.jsonl RUN_ID}
id=${2:?usage: sh check-trace.sh TRACE.jsonl RUN_ID}
case "$id" in *[!a-zA-Z0-9_-]*|'') printf '%s\n' 'unsafe run ID' >&2; exit 64;; esac
repo=$(git rev-parse --show-toplevel)
here=$repo/toy/licium-go-idp/tracecheck
trace=$(realpath -- "$trace")
suite=$here/runs/$id
[ ! -e "$suite" ] || { printf '%s\n' 'run ID already exists' >&2; exit 73; }
mkdir -p "$here/runs"
mkdir "$suite"
cp -- "$trace" "$suite/actual-trace.jsonl"
cp -- "$here/fixtures/malformed-extra-field.jsonl" "$suite/malformed-extra-field.jsonl"
cp -- "$here/fixtures/malformed-duplicate-key.jsonl" "$suite/malformed-duplicate-key.jsonl"

sh "$here/run.sh" "$trace" "$suite/intact"
grep -F 'Model checking completed. No error has been found.' "$suite/intact/tlc.stdout" >/dev/null
grep -E '[0-9]+ states generated, [0-9]+ distinct states found' "$suite/intact/tlc.stdout" >/dev/null

# Change one reported status while preserving the actual receive schedule.
# The row remains schema-valid and must deadlock in TLC.
jq -c 'if input_line_number == 1 then .result.strict = "conflict" else . end' \
	"$trace" >"$suite/wrong-result.jsonl"
if sh "$here/run.sh" "$suite/wrong-result.jsonl" "$suite/wrong-result"; then
	printf '%s\n' 'wrong-result mutation unexpectedly passed' >&2
	exit 1
fi
grep -F 'Deadlock reached' "$suite/wrong-result/tlc.stdout" >/dev/null

# Add an unreceived root to the first login evaluation only; strict schema
# still passes, but the trace-constrained transition must deadlock.
jq -c 'if input_line_number == 11 and .op == "evaluate" then
	.result.heads += [99] | .result.basis += [99]
else . end' "$trace" >"$suite/phantom-head.jsonl"
if sh "$here/run.sh" "$suite/phantom-head.jsonl" "$suite/phantom-head"; then
	printf '%s\n' 'phantom-head mutation unexpectedly passed' >&2
	exit 1
fi
grep -F 'Deadlock reached' "$suite/phantom-head/tlc.stdout" >/dev/null

# A distinct order control swaps D's first and third receive events while
# retaining both rows' old results. The event multiset is conserved, but the
# first row's observation can no longer match the reordered transition.
jq -s -c '.[0].event as $first | .[2].event as $third |
	.[0].event = $third | .[2].event = $first | .[]' \
	"$trace" >"$suite/swapped-events.jsonl"
if sh "$here/run.sh" "$suite/swapped-events.jsonl" "$suite/swapped-events"; then
	printf '%s\n' 'swapped-event-order control unexpectedly passed' >&2
	exit 1
fi
grep -F 'Deadlock reached' "$suite/swapped-events/tlc.stdout" >/dev/null

# Exact object keys are part of the input contract; malformed JSONL must be
# rejected before a TLC stdout file exists.
if sh "$here/run.sh" "$suite/malformed-extra-field.jsonl" "$suite/malformed"; then
	printf '%s\n' 'malformed schema control unexpectedly passed' >&2
	exit 1
fi
[ ! -e "$suite/malformed/tlc.stdout" ]
[ -s "$suite/malformed/converter.stderr" ]
grep -F 'row 1: unexpected keys or operation' "$suite/malformed/converter.stderr" >/dev/null

if sh "$here/run.sh" "$suite/malformed-duplicate-key.jsonl" "$suite/malformed-duplicate-key"; then
	printf '%s\n' 'duplicate-key schema control unexpectedly passed' >&2
	exit 1
fi
[ ! -e "$suite/malformed-duplicate-key/tlc.stdout" ]
grep -F 'duplicate JSON object key' "$suite/malformed-duplicate-key/converter.stderr" >/dev/null

printf '%s\n' 'intact=pass wrong-result=deadlock phantom-head=deadlock event-swap=deadlock malformed-extra=reject malformed-duplicate=reject' >"$suite/result.txt"
printf '%s\n' "toy/licium-go-idp/tracecheck/runs/$id"
