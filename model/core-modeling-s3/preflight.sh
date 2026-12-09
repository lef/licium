#!/bin/sh
# shellcheck shell=sh
# Purpose: retain bounded Java/TLC startup evidence in a fresh directory.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
out=${1:?fresh output directory required}
mode=${2:?version or help required}
[ ! -e "$out" ] || exit 64
mkdir -p "$out"
out=$(CDPATH='' cd -- "$out" && pwd)
cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/licium-tlc-s3
printf '%s  %s\n' 936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 \
    "$cache/tla2tools-1.7.4.jar" | sha256sum -c - >"$out/tool-check.log"
case "$mode" in
    version) set -- -version ;;
    help) set -- -cp "$cache/tla2tools-1.7.4.jar" tlc2.TLC -help ;;
    *) exit 64 ;;
esac
export S3_JAVA="$cache/jre/bin/java"
export E140_GUARD_INTERVAL_SECONDS=1 E140_GUARD_TIMEOUT_SECONDS=45
export E140_GUARD_MAX_LOAD_X100=200 E140_GUARD_MIN_MEM_AVAILABLE_PCT=50
export E140_GUARD_MAX_TASKS=8 E140_GUARD_MAX_TMP_KB=16384
set +e
sh "$here/../receipt-six-peer-convergence/resource-guard.sh" "$out/guard" \
    sh "$here/bounded-java.sh" "$@" >"$out/guard.log" 2>&1
status=$?
set -e
printf '%s\n' "$status" >"$out/exit-status"
exit "$status"
