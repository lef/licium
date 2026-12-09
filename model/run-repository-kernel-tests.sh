#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
for s in "$root/test-e25-conditional-semantic-identity.sh" "$root/test-e26-root-materialization.sh" "$root/test-e27-root-handle-state-equivalence.sh" "$root/test-e28-immutable-put-contract.sh" "$root/test-e29-conditional-publication.sh" "$root/test-e30-layout-completeness.sh"; do sh "$s"; done
for s in "$root/self-test-e25-conditional-semantic-identity.sh" "$root/self-test-e26-root-materialization.sh" "$root/self-test-e27-root-handle-state-equivalence.sh" "$root/self-test-e28-immutable-put-contract.sh" "$root/self-test-e29-conditional-publication.sh" "$root/self-test-e30-layout-completeness.sh"; do sh "$s"; done
echo '6 targeted tests and 11 negative identities passed'
