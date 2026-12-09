#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
sh "$root/evaluation-kernel/assert-e61-source.sh" "$root/experiments/e61-pinned-input-closure/source.sql"
sh "$root/test-e61-pinned-input-closure.sh"
sh "$root/self-test-e61-pinned-input-closure.sh"
sh "$root/evaluation-kernel/assert-e62-source.sh" "$root/experiments/e62-executor-capability/source.sql" "$root/experiments/e62-executor-capability/harness.sql" "$root/experiments/e62-executor-capability/source-local.sql" "$root/experiments/e62-executor-capability/source-peer.sql"
sh "$root/test-e62-executor-capability.sh"
sh "$root/self-test-e62-executor-capability.sh"
sh "$root/evaluation-kernel/assert-e63-source.sh" "$root/experiments/e63-dependency-composition/source.sql"
sh "$root/test-e63-dependency-composition.sh"
sh "$root/self-test-e63-dependency-composition.sh"
sh "$root/evaluation-kernel/assert-e64-source.sh" "$root/experiments/e64-evaluation-identity/source.sql"
sh "$root/test-e64-evaluation-identity.sh"
sh "$root/self-test-e64-evaluation-identity.sh"
sh "$root/evaluation-kernel/assert-e65-source.sh" "$root/experiments/e65-executor-equivalence/source.sql" "$root/experiments/e65-executor-equivalence/source-local.sql" "$root/experiments/e65-executor-equivalence/source-peer.sql"
sh "$root/test-e65-executor-equivalence.sh"
sh "$root/self-test-e65-executor-equivalence.sh"
sh "$root/evaluation-kernel/assert-e66-source.sh" "$root/experiments/e66-observed-effect/source.sql"
sh "$root/test-e66-observed-effect.sh"
sh "$root/self-test-e66-observed-effect.sh"
echo '6 evaluation-kernel targeted tests and 28 negative identities passed'
