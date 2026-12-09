#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e60-pinned-trust-result.sh
if ! test -x "$runner"; then echo 'not ok e60-pinned-trust-result: implementation missing' >&2; exit 1; fi
exec "$runner"
