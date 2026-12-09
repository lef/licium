# shellcheck shell=sh
Describe 'upper-layer Evidence adapters'
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    TEST_ROOT=$(mktemp -d)
  }
  cleanup() { rm -rf "$TEST_ROOT"; }
  BeforeEach 'setup'
  AfterEach 'cleanup'

  It 'maps fixed OIDC output through an explicit mapping'
    When run sh "$PROJECT_ROOT/bin/adapter-oidc.sh" \
      "$PROJECT_ROOT/fixtures/oidc-evidence.json" "$PROJECT_ROOT/fixtures/mapping-v1.tsv"
    The status should be success
    The output should equal 'evidence-a	entity-lef	display-name	text	lef	occurrence-a	binding-a	input-a	definition-a	executor-a	provenance-a'
  End

  It 'verifies a signed M2M envelope before mapping it'
    When run sh "$PROJECT_ROOT/bin/adapter-m2m.sh" \
      "$PROJECT_ROOT/fixtures/m2m-envelope.tsv" "$PROJECT_ROOT/fixtures/m2m-signature.bin" \
      "$PROJECT_ROOT/fixtures/m2m-public.pem" "$PROJECT_ROOT/fixtures/mapping-v1.tsv"
    The status should be success
    The output should equal 'evidence-b	entity-lef	display-name	text	lef	occurrence-b	binding-b	input-b	definition-b	executor-b	provenance-b'
  End

  It 'emits no Evidence for a tampered M2M envelope'
    sed 's/lef/mallory/' "$PROJECT_ROOT/fixtures/m2m-envelope.tsv" >"$TEST_ROOT/tampered.tsv"
    When run sh "$PROJECT_ROOT/bin/adapter-m2m.sh" \
      "$TEST_ROOT/tampered.tsv" "$PROJECT_ROOT/fixtures/m2m-signature.bin" \
      "$PROJECT_ROOT/fixtures/m2m-public.pem" "$PROJECT_ROOT/fixtures/mapping-v1.tsv"
    The status should be failure
    The output should be blank
    The error should equal 'E120_SIGNATURE_INVALID'
  End
End
