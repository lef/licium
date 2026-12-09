Describe 'E125-E131 evaluation algebra validator'
  PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)

  It 'matches frozen E125-E131 relations'
    When run sh "$PROJECT_ROOT/verify.sh"
    The status should be success
    The output should include 'E125_E131_VERIFY_VALID'
  End

  It 'kills every declared negative identity'
    When run sh "$PROJECT_ROOT/self-test.sh"
    The status should be success
    The output should include 'E125_E131_SELF_TEST_VALID'
  End
End
