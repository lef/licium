Describe 'E178-E185 collision and transport harness'
  project_dir() { CDPATH='' cd -- "$SHELLSPEC_PROJECT_ROOT" && pwd; }

  It 'matches independent normal evaluators'
    When run sh "$(project_dir)/bin/verify-normal.sh"
    The status should be success
    The output should include 'E178_E184_NORMAL_VALID'
  End

  It 'compares every delivery permutation'
    When run sh "$(project_dir)/bin/verify-schedules.sh"
    The status should be success
    The output should include 'E180_SCHEDULE_PARITY_VALID rows=720'
  End

  It 'kills all decision-site mutations'
    When run sh "$(project_dir)/bin/verify-mutations.sh"
    The status should be success
    The output should include 'E185_MUTATIONS_VALID mutations=12'
  End

  It 'converges three flat-file and three SQLite peers'
    When run sh "$(project_dir)/bin/verify-mixed-peers.sh"
    The status should be success
    The output should include 'E180_MIXED_BACKEND_CONVERGENCE_VALID topologies=3 directions=2 peers=6 flat=3 sqlite=3 roots=8 publications=13 headset_variants=1 duplicate_idempotent=1 resume_unchanged=1'
  End

  It 'rejects an unknown mutation'
    When run env LICIUM_MUTATION=CM99 sh "$(project_dir)/bin/evaluate-posix.sh" "${SHELLSPEC_TMPBASE}/unknown-out"
    The status should be failure
    The stderr should include 'E178_E185_UNKNOWN_MUTATION'
  End
End
