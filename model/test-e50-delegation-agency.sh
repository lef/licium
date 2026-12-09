#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/identity-evaluation/run-e50-delegation-agency.sh
if ! test -x "$runner"; then
    echo 'not ok e50-delegation-agency: implementation missing' >&2
    exit 1
fi
exec "$runner"
