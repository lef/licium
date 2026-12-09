#!/bin/sh
# shellcheck shell=sh

Describe "E81-E87 Sync scenario"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    SCENARIO="$PROJECT_ROOT/bin/scenario.sh"
    TEST_ROOT=$(mktemp -d)
  }
  BeforeEach 'setup'
  AfterEach 'rm -rf "$TEST_ROOT"'

  It "produces all seven normalized reports"
    When run script "$SCENARIO" "$TEST_ROOT/run" normal
    The status should be success
    The output should include "E81_E87_SCENARIO_VALID"
    The path "$TEST_ROOT/run/reports/e87-receipts.tsv" should be file
  End
End
