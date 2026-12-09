#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e22-contradictory-view"; then echo 'ok e22-contradictory-view-targeted'; else s=$?; echo "not ok e22-contradictory-view-targeted: inner status $s" >&2; exit 1; fi
