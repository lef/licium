#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e25-conditional-semantic-identity"; then echo 'ok e25-conditional-semantic-identity-targeted'; else s=$?; echo "not ok e25-conditional-semantic-identity-targeted: inner status $s" >&2; exit 1; fi
