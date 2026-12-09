#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e44-offline-multi-head.sh

if ! test -x "$runner"
then
    echo 'not ok e44-offline-multi-head: implementation missing' >&2
    exit 1
fi

exec "$runner"
