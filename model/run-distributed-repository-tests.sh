#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

for test_script in \
    "$root/test-e19-delivery-idempotency.sh" \
    "$root/test-e20-finite-merge-algebra.sh" \
    "$root/test-e21-pending-retraction.sh" \
    "$root/test-e22-contradictory-view.sh" \
    "$root/test-e23-frontier-normalization.sh" \
    "$root/test-e24-single-owner-enrollment.sh"
do
    sh "$test_script"
done

for self_test in \
    "$root/self-test-e19-delivery-idempotency.sh" \
    "$root/self-test-e20-finite-merge-algebra.sh" \
    "$root/self-test-e21-pending-retraction.sh" \
    "$root/self-test-e22-contradictory-view.sh" \
    "$root/self-test-e23-frontier-normalization.sh" \
    "$root/self-test-e24-single-owner-enrollment.sh"
do
    sh "$self_test"
done

echo '6 targeted tests and 8 negative identities passed'
