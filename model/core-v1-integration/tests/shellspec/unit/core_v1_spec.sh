#!/bin/sh
# shellcheck shell=sh
Describe "Core v1 integration components"
  setup_root() { PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd); }
  BeforeAll 'setup_root'

  It "enforces Definition validation precedence"
    When run sh "$PROJECT_ROOT/bin/verify-validation.sh"
    The status should be success
    The output should include "CORE_V1_VALIDATION_VALID"
  End

  It "binds complete Receipts before Evaluation"
    When run sh "$PROJECT_ROOT/bin/verify-receipt-bindings.sh"
    The status should be success
    The output should include "CORE_V1_RECEIPT_BINDINGS_VALID"
  End

  It "keeps failed Effects free of partial Repository deltas"
    When run sh "$PROJECT_ROOT/bin/verify-effects.sh"
    The status should be success
    The output should include "CORE_V1_EFFECT_CONTROLS_VALID"
  End

  It "resolves the living-test evidence inventory"
    When run sh "$PROJECT_ROOT/bin/verify-living-tests.sh"
    The status should be success
    The output should include "CORE_V1_LIVING_TESTS_VALID"
  End
End
