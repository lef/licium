#!/bin/sh

set -eu

dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
sh "$dir/../assert-output.sh" \
    e17-opaque-root-handle "$dir/expected.tsv" -- \
    sh "$dir/run-sqlite.sh"
