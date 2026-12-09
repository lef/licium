#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

if sh "$root/run-experiments.sh" "$root/experiments/e20-finite-merge-algebra"
then
    echo 'ok e20-finite-merge-algebra-targeted'
else
    status=$?
    printf 'not ok e20-finite-merge-algebra-targeted: inner status %s\n' "$status" >&2
    exit 1
fi
