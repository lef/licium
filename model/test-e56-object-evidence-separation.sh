#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/trust-temporal/run-e56-object-evidence-separation.sh
if ! test -x "$runner"; then echo 'not ok e56-object-evidence-separation: implementation missing' >&2; exit 1; fi
exec "$runner"
