#!/bin/sh
# shellcheck shell=sh
Describe "E140-E147 deterministic model components"
  setup_root() { PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd); }
  BeforeAll 'setup_root'
  setup() { TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/e140-spec.XXXXXX"); }
  cleanup() { rm -rf "$TEST_ROOT"; }
  BeforeEach 'setup'
  AfterEach 'cleanup'
  It "derives the exact validation ledger"
    When run sh "$PROJECT_ROOT/bin/ledger.sh"
    The status should be success
    The output should include "V12"
    The output should include "receipt-merge-b-v2"
  End

  It "keeps local and synchronized eligibility distinct"
    When run sh "$PROJECT_ROOT/bin/eligibility.sh"
    The status should be success
    The output should include "Q02	local-only	RECEIPT_NOT_AVAILABLE"
    The output should include "Q02	synchronized	eligible"
  End

  It "normalizes capability order in Prepared cache keys"
    When run sh "$PROJECT_ROOT/bin/cache.sh" "$TEST_ROOT"
    The status should be success
    The output should include "reversed-capabilities	hit"
  End
End
