#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/identity-evaluation/run-e48-identity-definition.sh

if ! test -x "$runner"
then
    echo 'not ok e48-identity-definition: implementation missing' >&2
    exit 1
fi

exec "$runner"
