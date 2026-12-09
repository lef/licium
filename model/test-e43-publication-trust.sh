#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e43-publication-trust.sh

if ! test -x "$runner"
then
    echo 'not ok e43-publication-trust: implementation missing' >&2
    exit 1
fi

exec "$runner"
