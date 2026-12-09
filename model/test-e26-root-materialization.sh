#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e26-root-materialization"; then echo 'ok e26-root-materialization-targeted'; else s=$?; echo "not ok e26-root-materialization-targeted: inner status $s" >&2; exit 1; fi
