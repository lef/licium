#!/bin/sh
# shellcheck shell=sh

Describe 'E170-E177 semantic composition audit'
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)
    TEST_ROOT=$(mktemp -d)
  }
  cleanup() { rm -rf "$TEST_ROOT"; }
  BeforeEach 'setup'
  AfterEach 'cleanup'

  It 'rejects a non-fresh POSIX output directory'
    mkdir "$TEST_ROOT/existing"
    When run sh "$PROJECT_ROOT/bin/evaluate-posix.sh" "$TEST_ROOT/existing"
    The status should be failure
    The stderr should include 'E170_E177_OUTDIR_NOT_FRESH'
  End

  It 'rejects a non-fresh SQLite output directory'
    mkdir "$TEST_ROOT/existing"
    When run sh "$PROJECT_ROOT/bin/evaluate-sqlite.sh" "$TEST_ROOT/existing"
    The status should be failure
    The stderr should include 'E170_E177_OUTDIR_NOT_FRESH'
  End

  It 'matches independent quick evaluations and frozen reports'
    When run sh "$PROJECT_ROOT/bin/verify-quick.sh"
    The status should be success
    The stdout should include 'E170_E177_QUICK_VALID'
    The stderr should be blank
  End

  It 'kills eight actual-artifact mutations'
    When run sh "$PROJECT_ROOT/bin/verify-mutations.sh"
    The status should be success
    The stdout should include 'E170_E177_MUTATIONS_VALID mutations=8'
    The stderr should be blank
  End
End
