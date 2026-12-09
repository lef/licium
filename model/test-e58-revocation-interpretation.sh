#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e58-revocation-interpretation.sh
if ! test -x "$runner"; then echo 'not ok e58-revocation-interpretation: implementation missing' >&2; exit 1; fi
exec "$runner"
