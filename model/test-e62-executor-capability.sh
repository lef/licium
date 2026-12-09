#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/evaluation-kernel/run-e62-executor-capability.sh
if ! test -x "$runner"; then echo 'not ok e62-executor-capability: implementation missing' >&2; exit 1; fi
exec "$runner"
