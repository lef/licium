#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e46-executor-equivalence.sh

if ! test -x "$runner"
then
    echo 'not ok e46-executor-equivalence: implementation missing' >&2
    exit 1
fi

exec "$runner"
