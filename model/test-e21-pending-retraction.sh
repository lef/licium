#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e21-pending-retraction"; then echo 'ok e21-pending-retraction-targeted'; else s=$?; echo "not ok e21-pending-retraction-targeted: inner status $s" >&2; exit 1; fi
