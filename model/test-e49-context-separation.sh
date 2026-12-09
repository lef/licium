#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/identity-evaluation/run-e49-context-separation.sh

if ! test -x "$runner"
then
    echo 'not ok e49-context-separation: implementation missing' >&2
    exit 1
fi

exec "$runner"
