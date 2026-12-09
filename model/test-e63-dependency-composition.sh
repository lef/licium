#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/evaluation-kernel/run-e63-dependency-composition.sh
if ! test -x "$runner"; then echo 'not ok e63-dependency-composition: implementation missing' >&2; exit 1; fi
exec "$runner"
