#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e41-root-receipt-view.sh

if ! test -x "$runner"
then
    echo 'not ok e41-root-receipt-view: implementation missing' >&2
    exit 1
fi

exec "$runner"
