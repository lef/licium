#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e29-conditional-publication"; then echo 'ok e29-conditional-publication-targeted'; else s=$?; echo "not ok e29-conditional-publication-targeted: inner status $s" >&2; exit 1; fi
