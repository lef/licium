Describe 'E194-E197 real-path correction oracles'
  run_group() {
    work=$(mktemp -d)
    sh "$SHELLSPEC_PROJECT_ROOT/bin/verify.sh" "$work/run" "$1"
  }
  It 'rejects malformed mapping without publishing partial artifacts'
    When run run_group protocol
    The status should be success
    The output should include 'E194_E197_ORACLE group=protocol failures=0'
  End
  It 'preserves set laws, source facts and independent exact relations'
    When run run_group algebra
    The status should be success
    The output should include 'E194_E197_ORACLE group=algebra failures=0'
  End
  It 'observes sequence order and provenance associations beyond counts'
    When run run_group sequence
    The status should be success
    The output should include 'E194_E197_ORACLE group=sequence failures=0'
  End
  It 'fails complete evaluation when an input is unavailable'
    When run run_group errors
    The status should be success
    The output should include 'E194_E197_ORACLE group=errors failures=0'
  End
End
