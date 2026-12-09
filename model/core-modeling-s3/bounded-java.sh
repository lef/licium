#!/bin/sh
# shellcheck shell=sh
# Purpose: execute exactly one JVM with PLAN.md's memory/CPU/file limits.
set -eu
java=${S3_JAVA:?exact Java executable required}
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS JDK_JAVA_OPTIONS
export LC_ALL=C LANG=C TZ=UTC
# Bound glibc arena proliferation without increasing the address-space ceiling.
export MALLOC_ARENA_MAX=2
exec prlimit --as=805306368 --cpu=30 --fsize=8388608 --core=0 -- \
    "$java" -Xms16m -Xmx96m -Xss256k -XX:+UseSerialGC \
    -XX:ReservedCodeCacheSize=32m -XX:MaxMetaspaceSize=64m \
    -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
    -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
    "-Djava.io.tmpdir=${TMPDIR:?guard TMPDIR required}" "$@"
