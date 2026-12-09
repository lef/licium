#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e42-unaccepted-root-non-leakage.sh

if ! test -x "$runner"
then
    echo 'not ok e42-unaccepted-root-non-leakage: implementation missing' >&2
    exit 1
fi

exec "$runner"
