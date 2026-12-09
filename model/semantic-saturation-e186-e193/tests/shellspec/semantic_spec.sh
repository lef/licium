Describe 'E186-E193 semantic saturation harness'
  project_dir() { CDPATH='' cd -- "$SHELLSPEC_PROJECT_ROOT" && pwd; }

  It 'validates exact inherited evidence predicates'
    When run sh "$(project_dir)/bin/verify-inherited-evidence.sh"
    The status should be success
    The output should include 'E186_INHERITED_EVIDENCE_VALID rows=1 claim=eight-axis-pin-validation predicates=8'
  End

  It 'matches normal evaluators and actual rename closure'
    When run sh -c 'w=$(mktemp -d); sh "$1/bin/verify-normal.sh" "$w/run"' _ "$(project_dir)"
    The status should be success
    The output should include 'E186_RENAMING_VALID executed_fixtures=17 inherited_exact=4 backends=2 protocol_mapper=1'
    The output should include 'E186_E193_NORMAL_VALID reports=14 backends=2 rename_gate=1'
    The stderr should include 'oidc-provider WARNING'
  End

  It 'converges the mixed six-peer store'
    When run sh -c 'w=$(mktemp -d); sh "$1/bin/verify-mixed-peers.sh" "$w/run"' _ "$(project_dir)"
    The status should be success
    The output should include 'E191_MIXED_BACKEND_CONVERGENCE_VALID peers=6 flat=3 sqlite=3 directions=2 payloads=30 duplicate_replay_unchanged=1'
    The stderr should include 'oidc-provider WARNING'
  End

  It 'binds actual protocol Evidence and provenance'
    When run sh -c 'w=$(mktemp -d); sh "$1/bin/verify-protocol-integration.sh" "$w/run"' _ "$(project_dir)"
    The status should be success
    The output should include 'E191_ACTUAL_PROTOCOL_INTEGRATION_VALID producers=2 occurrences=2 provenance=2 local_evaluations=2 protocol_vocabulary=0 binding_controls=2'
    The stderr should include 'oidc-provider WARNING'
  End

  It 'resolves nineteen unique living entrypoints'
    When run sh -c 'w=$(mktemp -d); sh "$1/bin/verify-living-inventory.sh" "$w/run"' _ "$(project_dir)"
    The status should be success
    The output should include 'E193_LIVING_INVENTORY_VALID suites=19 run=1 inherit=18 unique_entrypoints=19 oidc_routes=3'
  End

  It 'rejects an unknown semantic mutation'
    When run env LICIUM_MUTATION=ST99 sh "$(project_dir)/bin/evaluate-posix.sh" "${SHELLSPEC_TMPBASE}/unknown-out"
    The status should be failure
    The stderr should include 'E186_MUTATION_UNSUPPORTED ST99'
  End
End
