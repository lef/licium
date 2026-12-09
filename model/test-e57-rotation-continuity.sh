#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e57-rotation-continuity.sh
if ! test -x "$runner"; then echo 'not ok e57-rotation-continuity: implementation missing' >&2; exit 1; fi
exec "$runner"
