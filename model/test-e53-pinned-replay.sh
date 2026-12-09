#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); runner=$root/identity-evaluation/run-e53-pinned-replay.sh
if ! test -x "$runner"; then echo 'not ok e53-pinned-replay: implementation missing' >&2; exit 1; fi
exec "$runner"
