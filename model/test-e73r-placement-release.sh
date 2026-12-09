#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec "$root/run-experiments.sh" "$root/experiments/e73r-placement-release"
