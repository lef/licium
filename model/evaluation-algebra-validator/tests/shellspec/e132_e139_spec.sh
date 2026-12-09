Describe 'E132-E139 validator adversarial closure'
  PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)

  It 'matches exhaustive and receipt relations'
    When run sh "$PROJECT_ROOT/verify-adversarial.sh"
    The status should be success
    The output should include 'E132_E139_VERIFY_VALID'
  End

  It 'kills every declared adversarial identity'
    When run sh "$PROJECT_ROOT/self-test-adversarial.sh"
    The status should be success
    The output should include 'E132_E139_SELF_TEST_VALID'
  End
End
