#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

sh "$root/test-e41-root-receipt-view.sh"
sh "$root/self-test-e41-root-receipt-view.sh"
sh "$root/test-e42-unaccepted-root-non-leakage.sh"
sh "$root/self-test-e42-unaccepted-root-non-leakage.sh"
sh "$root/test-e43-publication-trust.sh"
sh "$root/self-test-e43-publication-trust.sh"
sh "$root/test-e44-offline-multi-head.sh"
sh "$root/self-test-e44-offline-multi-head.sh"
sh "$root/test-e45-accepted-merge-reduction.sh"
sh "$root/self-test-e45-accepted-merge-reduction.sh"
sh "$root/test-e46-executor-equivalence.sh"
sh "$root/self-test-e46-executor-equivalence.sh"
sh "$root/test-e47-publication-observation.sh"
sh "$root/self-test-e47-publication-observation.sh"

echo '7 publication/view targeted tests and 10 negative identities passed'
