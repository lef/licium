#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); runner=$root/identity-evaluation/run-e54-result-envelope.sh
if ! test -x "$runner"; then echo 'not ok e54-result-envelope: implementation missing' >&2; exit 1; fi
exec "$runner"
