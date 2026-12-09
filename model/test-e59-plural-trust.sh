#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e59-plural-trust.sh
if ! test -x "$runner"; then echo 'not ok e59-plural-trust: implementation missing' >&2; exit 1; fi
exec "$runner"
