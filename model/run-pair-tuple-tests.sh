#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

sh "$root/tdd/pt1-canonical-atomic-form/test.sh"
sh "$root/tdd/pt2-f5-provenance-idempotency/test.sh"
sh "$root/tdd/pt2-f6-targeted-retraction/test.sh"
sh "$root/tdd/pt2-f7-valid-contradiction/test.sh"
sh "$root/tdd/pt2-comparison-matrix/test.sh"
sh "$root/tdd/pt3-f8-context/test.sh"
sh "$root/tdd/pt3-f9-grant/test.sh"
sh "$root/tdd/pt3-lineage-matrix/test.sh"
sh "$root/tdd/pt4-sqlite-parity/test.sh"
sh "$root/tdd/pt4-generic-kvs/test.sh"
sh "$root/tdd/pt4-measurement/test.sh"
sh "$root/tdd/pt4-spanner-document/test.sh"
sh "$root/tdd/pt4-filesystem-backend/test.sh"
sh "$root/tdd/pt5-decision-record/test.sh"
