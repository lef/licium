#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

sh "$root/tdd/e31-restart/test.sh"
sh "$root/tdd/e32-atomicity/test-root-construction.sh"
sh "$root/tdd/e32-atomicity/test-normalized-root-completeness.sh"
sh "$root/tdd/e32-atomicity/test-packed-root-construction.sh"
sh "$root/tdd/e32-atomicity/test-publication.sh"
sh "$root/tdd/e33-competing-publish/test.sh"
sh "$root/tdd/e34-layout/test.sh"
sh "$root/tdd/e35-retention/test-forget.sh"
sh "$root/tdd/e35-retention/test-gc.sh"
sh "$root/tdd/e35-retention/test-backup.sh"
sh "$root/tdd/e35-retention/test-packed-gc.sh"
sh "$root/tdd/e35-retention/test-dependency-gc.sh"
sh "$root/tdd/e35-retention/test-publication-audit-gc.sh"

echo '13 kernel prototype checks passed'
