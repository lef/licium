#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
if sh "$root/run-experiments.sh" "$root/experiments/e28-immutable-put-contract"; then echo 'ok e28-immutable-put-contract-targeted'; else s=$?; echo "not ok e28-immutable-put-contract-targeted: inner status $s" >&2; exit 1; fi
