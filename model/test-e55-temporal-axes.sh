#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e55-temporal-axes.sh
if ! test -x "$runner"; then echo 'not ok e55-temporal-axes: implementation missing' >&2; exit 1; fi
exec "$runner"
