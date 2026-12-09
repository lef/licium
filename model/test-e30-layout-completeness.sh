#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e30-layout-completeness"; then echo 'ok e30-layout-completeness-targeted'; else s=$?; echo "not ok e30-layout-completeness-targeted: inner status $s" >&2; exit 1; fi
