#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

sh "$root/tdd/er1-seal-checkpoint-bootstrap/test.sh"
sh "$root/tdd/er2-late-operations/test.sh"
sh "$root/tdd/er3-detach-restore-audit/test.sh"
sh "$root/tdd/er4-repeated-rotation/test.sh"
