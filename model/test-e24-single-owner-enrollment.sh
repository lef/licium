#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e24-single-owner-enrollment"; then echo 'ok e24-single-owner-enrollment-targeted'; else s=$?; echo "not ok e24-single-owner-enrollment-targeted: inner status $s" >&2; exit 1; fi
