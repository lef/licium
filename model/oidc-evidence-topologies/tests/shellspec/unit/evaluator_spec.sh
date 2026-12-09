#!/bin/sh
# shellcheck shell=sh

Describe "pinned broker Evidence evaluator"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    TEST_ROOT=$(mktemp -d)
    EVALUATE="$PROJECT_ROOT/bin/evaluate-evidence.sh"
    CLOSURES="$PROJECT_ROOT/fixtures/closures.tsv"
  }
  BeforeEach 'setup'
  cleanup() { rm -rf "$TEST_ROOT"; }
  AfterEach 'cleanup'

  It "accepts exact pins and derives the broker subject"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      chain B root-chain-b definition-chain-b profile-b tf-v1 aal2 ev-a root-auth-a authority-a account-a or >"$TEST_ROOT/request.tsv"
    EXPECTED_PREFIX=$(printf '%s\t%s\t%s' accepted sub-b-account-a aal1)
    When run sh "$EVALUATE" "$TEST_ROOT/request.tsv" "$CLOSURES"
    The status should be success
    The output should include "$EXPECTED_PREFIX"
    The stderr should be blank
  End

  It "rejects a shared root for independent AND"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      three J root-three-j definition-three-j profile-j tf-v1 aal1 ev-1,ev-2 root-shared-auth authority-1,authority-2 sub-1+sub-2 and >"$TEST_ROOT/request.tsv"
    EXPECTED_REJECTION=$(printf '%s\t%s\t%s' rejected insufficient-independent-evidence J)
    When run sh "$EVALUATE" "$TEST_ROOT/request.tsv" "$CLOSURES"
    The status should be success
    The output should eq "$EXPECTED_REJECTION"
    The stderr should be blank
  End
End
