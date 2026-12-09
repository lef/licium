#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/evaluation-kernel/run-e61-pinned-input-closure.sh
if ! test -x "$runner"; then echo 'not ok e61-pinned-input-closure: implementation missing' >&2; exit 1; fi
exec "$runner"
