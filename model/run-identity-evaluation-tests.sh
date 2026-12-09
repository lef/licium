#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
sentinel=$root/identity-evaluation/assert-source-sentinel.sh

"$sentinel" e48 "$root/experiments/e48-identity-definition/source.sql" "SELECT COUNT(*) FROM pair WHERE value LIKE 'must-not-leak-%';"
"$sentinel" e49 "$root/experiments/e49-context-separation/source.sql" "SELECT COUNT(*) FROM pair WHERE value LIKE 'must-not-leak-%';"
"$sentinel" e51 "$root/experiments/e51-multi-head-identity/source.sql" "SELECT COUNT(*) FROM root_fact WHERE object_value='recovery-secret-a';"
"$sentinel" e52 "$root/experiments/e52-context-delegation-safety/source.sql" "SELECT COUNT(*) FROM secret;"
"$sentinel" e54 "$root/experiments/e54-result-envelope/source.sql" "SELECT COUNT(*) FROM secret;"

sh "$root/test-e48-identity-definition.sh"
sh "$root/self-test-e48-identity-definition.sh"
sh "$root/test-e49-context-separation.sh"
sh "$root/self-test-e49-context-separation.sh"
sh "$root/test-e50-delegation-agency.sh"
sh "$root/self-test-e50-delegation-agency.sh"
sh "$root/test-e51-multi-head-identity.sh"
sh "$root/self-test-e51-multi-head-identity.sh"
sh "$root/identity-evaluation/assert-e51r-source.sh" "$root/experiments/e51r-definition-graph/source.sql"
sh "$root/test-e51r-definition-graph.sh"
sh "$root/self-test-e51r-definition-graph.sh"
sh "$root/test-e52-context-delegation-safety.sh"
sh "$root/self-test-e52-context-delegation-safety.sh"
sh "$root/test-e53-pinned-replay.sh"
sh "$root/self-test-e53-pinned-replay.sh"
sh "$root/test-e54-result-envelope.sh"
sh "$root/self-test-e54-result-envelope.sh"

echo '8 identity-evaluation targeted tests and 32 negative identities passed'
