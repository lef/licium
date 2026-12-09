#!/bin/sh
# shellcheck shell=sh

Describe "E74-E80 six-peer scenario"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    SCENARIO="$PROJECT_ROOT/bin/scenario.sh"
    TEST_ROOT=$(mktemp -d)
  }
  BeforeEach 'setup'

  cleanup() {
    rm -rf "$TEST_ROOT"
  }
  AfterEach 'cleanup'

  It "produces all seven normalized reports"
    When run script "$SCENARIO" "$TEST_ROOT/run"
    The status should be success
    The output should include "E74_E80_SCENARIO_VALID"
    The stderr should be blank
    The path "$TEST_ROOT/run/reports/e80-final-replay.tsv" should be file
  End
End
