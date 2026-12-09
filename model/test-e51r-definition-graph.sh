#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/identity-evaluation/run-e51r-definition-graph.sh

if ! test -x "$runner"; then
    echo 'not ok e51r-definition-graph: implementation missing' >&2
    exit 1
fi

exec "$runner"
