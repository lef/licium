#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/publication-view/run-e47-publication-observation.sh

if ! test -x "$runner"
then
    echo 'not ok e47-publication-observation: implementation missing' >&2
    exit 1
fi

exec "$runner"
