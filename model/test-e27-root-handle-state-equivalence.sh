#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e27-root-handle-state-equivalence"; then echo 'ok e27-root-handle-state-equivalence-targeted'; else s=$?; echo "not ok e27-root-handle-state-equivalence-targeted: inner status $s" >&2; exit 1; fi
