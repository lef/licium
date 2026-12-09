#!/bin/sh
# shellcheck shell=sh

Describe "deterministic trace scheduler"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    TEST_ROOT=$(mktemp -d)
    TRACE="$TEST_ROOT/trace.tsv"
  }
  BeforeEach 'setup'
  cleanup() { rm -rf "$TEST_ROOT"; }
  AfterEach 'cleanup'

  It "rejects an unknown operation before Repository creation"
    printf 'UNKNOWN\tA\n' >"$TRACE"
    When run sh "$PROJECT_ROOT/bin/scheduler.sh" "$TRACE" "$TEST_ROOT/work"
    The status should be failure
    The stderr should include "SCHEDULER_OPERATION_INVALID"
    The path "$TEST_ROOT/work/peers/A" should not be exist
  End

  It "replays the fixed eight-operation trace"
    When run sh "$PROJECT_ROOT/bin/e88.sh" "$TEST_ROOT/e88" "$TEST_ROOT/report.tsv"
    The status should be success
    The stderr should be blank
    The contents of file "$TEST_ROOT/report.tsv" should include "byte-identical"
  End
End
