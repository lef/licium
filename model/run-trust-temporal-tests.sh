#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
sh "$root/trust-temporal/assert-e55-source.sh" "$root/experiments/e55-temporal-axes/source.sql"
sh "$root/test-e55-temporal-axes.sh"
sh "$root/self-test-e55-temporal-axes.sh"
sh "$root/trust-temporal/assert-e56-source.sh" "$root/experiments/e56-object-evidence-separation/source.sql"
sh "$root/test-e56-object-evidence-separation.sh"
sh "$root/self-test-e56-object-evidence-separation.sh"
sh "$root/trust-temporal/assert-e57-source.sh" "$root/experiments/e57-rotation-continuity/source.sql"
sh "$root/test-e57-rotation-continuity.sh"
sh "$root/self-test-e57-rotation-continuity.sh"
sh "$root/trust-temporal/assert-e58-source.sh" "$root/experiments/e58-revocation-interpretation/source.sql"
sh "$root/test-e58-revocation-interpretation.sh"
sh "$root/self-test-e58-revocation-interpretation.sh"
sh "$root/trust-temporal/assert-e59-source.sh" "$root/experiments/e59-plural-trust/source.sql"
sh "$root/test-e59-plural-trust.sh"
sh "$root/self-test-e59-plural-trust.sh"
sh "$root/trust-temporal/assert-e60-source.sh" "$root/experiments/e60-pinned-trust-result/source.sql" "$root/experiments/e60-pinned-trust-result/source-local.sql" "$root/experiments/e60-pinned-trust-result/source-peer.sql"
sh "$root/test-e60-pinned-trust-result.sh"
sh "$root/self-test-e60-pinned-trust-result.sh"
echo '6 trust-temporal targeted tests and 28 negative identities passed'
