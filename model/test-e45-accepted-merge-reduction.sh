#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e45-accepted-merge-reduction.sh

if ! test -x "$runner"
then
    echo 'not ok e45-accepted-merge-reduction: implementation missing' >&2
    exit 1
fi

exec "$runner"
