#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); runner=$root/identity-evaluation/run-e52-context-delegation-safety.sh
if ! test -x "$runner"; then echo 'not ok e52-context-delegation-safety: implementation missing' >&2; exit 1; fi
exec "$runner"
