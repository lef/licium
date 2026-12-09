#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e23-frontier-normalization"; then echo 'ok e23-frontier-normalization-targeted'; else s=$?; echo "not ok e23-frontier-normalization-targeted: inner status $s" >&2; exit 1; fi
