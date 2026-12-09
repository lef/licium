#!/bin/sh
# shellcheck shell=sh

Describe 'E165-E168 independent normal evaluation'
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
    The stderr should include 'E165_POSIX_OUTDIR_NOT_FRESH'
  End

  It 'rejects a non-fresh SQLite output directory'
    mkdir "$TEST_ROOT/existing"
    When run sh "$PROJECT_ROOT/bin/evaluate-sqlite.sh" "$TEST_ROOT/existing"
    The status should be failure
    The stderr should include 'E165_SQLITE_OUTDIR_NOT_FRESH'
  End

  It 'matches all frozen normal relations and backend parity'
    When run sh "$PROJECT_ROOT/bin/verify-normal.sh"
    The status should be success
    The stdout should include 'E165_E168_NORMAL_VALID reports=13 executors=2'
    The stderr should be blank
  End

  It 'kills all sixteen decision-site mutations from actual artifacts'
    When run sh "$PROJECT_ROOT/bin/verify-mutations.sh"
    The status should be success
    The stdout should include 'E169_MUTATIONS_VALID mutations=16'
    The stderr should be blank
  End
End
