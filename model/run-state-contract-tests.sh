#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

sh "$root/tdd/e16-shadow-read/test.sh"
sh "$root/tdd/e17-opaque-root-handle/test.sh"
sh "$root/tdd/e18-atomic-publication/test.sh"
sh "$root/self-test-e18-atomic-publication.sh"

echo '4 state contract checks passed'
