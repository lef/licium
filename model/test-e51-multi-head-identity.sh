#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
runner=$root/identity-evaluation/run-e51-multi-head-identity.sh
if ! test -x "$runner"; then echo 'not ok e51-multi-head-identity: implementation missing' >&2; exit 1; fi
exec "$runner"
