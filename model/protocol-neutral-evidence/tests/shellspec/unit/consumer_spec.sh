# shellcheck shell=sh
Describe 'protocol-neutral Evidence consumer'
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    TEST_ROOT=$(mktemp -d)
    CONSUMER="$PROJECT_ROOT/bin/evaluate.sh"
    printf '%s\n' \
      'evidence-a	entity-lef	display-name	text	lef	occurrence-a	binding-a	input-a	definition-a	executor-a	provenance-a' \
      'evidence-b	entity-lef	display-name	text	lef	occurrence-b	binding-b	input-b	definition-b	executor-b	provenance-b' >"$TEST_ROOT/evidence.tsv"
  }
  cleanup() { rm -rf "$TEST_ROOT"; }
  BeforeEach 'setup'
  AfterEach 'cleanup'

  It 'converges equal semantic associations while preserving Evidence'
    When run sh "$CONSUMER" "$TEST_ROOT/evidence.tsv" all
    The status should be success
    The output should include 'view	entity-lef	display-name	text	lef'
    The output should include 'evidence	evidence-a	occurrence-a	binding-a	input-a	definition-a	executor-a	provenance-a'
    The output should include 'evidence	evidence-b	occurrence-b	binding-b	input-b	definition-b	executor-b	provenance-b'
  End

  It 'does not merge equal literals across different Entities'
    printf '%s\n' \
      'evidence-a	external-a	display-name	text	lef	occurrence-a	binding-a	input-a	definition-a	executor-a	provenance-a' \
      'evidence-b	external-b	display-name	text	lef	occurrence-b	binding-b	input-b	definition-b	executor-b	provenance-b' >"$TEST_ROOT/unmapped.tsv"
    When run sh "$CONSUMER" "$TEST_ROOT/unmapped.tsv" view
    The status should be success
    The line 1 of output should equal 'external-a	display-name	text	lef'
    The line 2 of output should equal 'external-b	display-name	text	lef'
  End
End
