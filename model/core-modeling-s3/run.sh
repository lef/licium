#!/bin/sh
# shellcheck shell=sh
# Purpose: execute one expected-first S3 configuration and preserve its full evidence.
# No automatic retry, background batches, limit override, or prior-test invocation.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
name=${1:?configuration name required}
out=${2:?fresh output directory required}
case "$name" in
    normal) invariant=none ;;
    mutant-latest) invariant=PinnedInput ;;
    mutant-checked) invariant=UseCondition ;;
    witness-old-head) invariant=NoOldHeadSuccess ;;
    witness-capability-failure) invariant=NoCapabilityFailure ;;
    *) exit 64 ;;
esac
[ ! -e "$out" ] || exit 64
mkdir -p "$out"
out=$(CDPATH='' cd -- "$out" && pwd)
cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/licium-tlc-s3
jar=$cache/tla2tools-1.7.4.jar
printf '%s  %s\n' 936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 \
    "$jar" | sha256sum -c - >"$out/tool-check.log"
sha256sum -c "$here/runs/tool-acquisition-001/runtime-files.sha256" >"$out/runtime-check.log"
sha256sum "$here/CheckUse.tla" "$here/$name.cfg" "$here/run.sh" \
    "$here/tlc-command.sh" "$here/bounded-java.sh" "$here/observe.awk" \
    "$here/../receipt-six-peer-convergence/resource-guard.sh" >"$out/source.sha256"
printf 'configuration\t%s\nexpected_invariant\t%s\n' "$name" "$invariant" >"$out/request.tsv"
printf '%s\n' PENDING >"$out/verdict"
export S3_JAVA="$cache/jre/bin/java"
export S3_RUN_DIR="$out"
export E140_GUARD_INTERVAL_SECONDS=1 E140_GUARD_TIMEOUT_SECONDS=45
export E140_GUARD_MAX_LOAD_X100=200 E140_GUARD_MIN_MEM_AVAILABLE_PCT=50
export E140_GUARD_MAX_TASKS=8 E140_GUARD_MAX_TMP_KB=16384
set +e
sh "$here/../receipt-six-peer-convergence/resource-guard.sh" "$out/guard" \
    /usr/bin/time -v -o "$out/process-resources.txt" \
    sh "$here/tlc-command.sh" "$jar" "$name.cfg" >"$out/guard.log" 2>&1
status=$?
set -e
printf '%s\n' "$status" >"$out/exit-status"
log=$out/guard/command.log
if ! grep -q 'E140_RESOURCE_GUARD_VALID.*remaining=0' "$out/guard.log"; then
    printf '%s\n' INCOMPLETE_GUARD >"$out/verdict"
    exit 1
fi
if [ "$name" = normal ]; then
    if [ "$status" -eq 0 ] && grep -q 'Model checking completed. No error has been found.' "$log" \
       && grep -q '0 states left on queue' "$log"; then
        printf '%s\n' COMPLETE_SAFETY >"$out/verdict"
    else
        printf '%s\n' INCOMPLETE_OR_UNEXPECTED >"$out/verdict"
        exit 1
    fi
else
    if [ "$status" -ne 0 ] && grep -Fq "Error: Invariant $invariant is violated." "$log" \
       && awk -v case_name="$name" -v state_file="$out/final-state.txt" \
          -f "$here/observe.awk" "$log" >"$out/observation.log"; then
        printf '%s\n' EXPECTED_TRACE >"$out/verdict"
    else
        printf '%s\n' INCOMPLETE_OR_UNEXPECTED >"$out/verdict"
        exit 1
    fi
fi
sed -n '1p' "$out/verdict"
