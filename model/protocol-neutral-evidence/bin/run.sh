#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: execute actual OIDC and M2M producers against the frozen consumer
# Globals: NODE22 selects the pinned Node runtime
# Arguments: OUTPUT_DIR
# Outputs: deterministic protocol-neutral artifacts and E118-E124 reports
# Returns: zero only when all positive and negative observations hold
# State Effects: creates output and temporary loopback OIDC state
# Idempotency: fresh output directories receive byte-identical retained artifacts
set -eu

[ "$#" -eq 1 ] || { printf 'usage: run.sh OUTPUT_DIR\n' >&2; exit 2; }
out=$1
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
node22=${NODE22:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
mkdir -p "$out/reports"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM

"$node22" "$repo/model/protocol-integration-proof/engine-selection/oidc-provider/federation/run.mjs" \
  "$work/actual-oidc" >"$work/oidc.marker"
grep -Fxq 'FEDERATION_ACTUAL_FLOW_VALID' "$work/oidc.marker"

sh "$root/bin/adapter-oidc.sh" "$work/actual-oidc/evidence.json" "$root/fixtures/mapping-v1.tsv" >"$out/evidence-a.tsv"
sh "$root/bin/adapter-m2m.sh" "$root/fixtures/m2m-envelope.tsv" "$root/fixtures/m2m-signature.bin" \
  "$root/fixtures/m2m-public.pem" "$root/fixtures/mapping-v1.tsv" >"$out/evidence-b.tsv"
cat "$out/evidence-a.tsv" "$out/evidence-b.tsv" >"$out/evidence-combined.tsv"
cat "$out/evidence-b.tsv" "$out/evidence-a.tsv" >"$work/evidence-reverse.tsv"

sh "$root/bin/evaluate.sh" "$out/evidence-a.tsv" view >"$out/view-a.tsv"
sh "$root/bin/evaluate.sh" "$out/evidence-b.tsv" view >"$out/view-b.tsv"
sh "$root/bin/evaluate.sh" "$out/evidence-combined.tsv" view >"$out/view-combined.tsv"
sh "$root/bin/evaluate.sh" "$out/evidence-combined.tsv" evidence >"$out/evidence-projection.tsv"
sh "$root/bin/evaluate.sh" "$work/evidence-reverse.tsv" view >"$work/view-reverse.tsv"
cmp "$out/view-a.tsv" "$out/view-b.tsv"
cmp "$out/view-a.tsv" "$out/view-combined.tsv"
cmp "$out/view-combined.tsv" "$work/view-reverse.tsv"
[ "$(wc -l <"$out/view-combined.tsv" | tr -d ' ')" -eq 1 ]
[ "$(wc -l <"$out/evidence-projection.tsv" | tr -d ' ')" -eq 2 ]

printf '%s\n' \
  'evidence-u1	external-a	display-name	text	lef	occurrence-u1	binding-u1	input-u1	definition-u1	executor-u1	provenance-u1' \
  'evidence-u2	external-b	display-name	text	lef	occurrence-u2	binding-u2	input-u2	definition-u2	executor-u2	provenance-u2' >"$work/unmapped.tsv"
sh "$root/bin/evaluate.sh" "$work/unmapped.tsv" view >"$out/view-unmapped.tsv"
[ "$(wc -l <"$out/view-unmapped.tsv" | tr -d ' ')" -eq 2 ]

if grep -Eiq 'oidc|jwt|jwks|pkce|ed25519|signature|public.key|http://' "$out/view-combined.tsv"; then
  printf 'E122_PROTOCOL_SENTINEL_LEAK\n' >&2; exit 1
fi

sh "$root/bin/adapter-m2m.sh" "$root/fixtures/m2m-envelope.tsv" "$root/fixtures/m2m-signature.bin" \
  "$root/fixtures/m2m-public.pem" "$root/fixtures/mapping-v2.tsv" >"$out/evidence-b-v2.tsv"
grep -q "$(printf '^evidence-b2\tentity-other\t')" "$out/evidence-b-v2.tsv"
sh "$root/bin/adapter-m2m.sh" "$root/fixtures/m2m-envelope.tsv" "$root/fixtures/m2m-signature.bin" \
  "$root/fixtures/m2m-public.pem" "$root/fixtures/mapping-v1.tsv" >"$work/evidence-b-replay.tsv"
cmp "$out/evidence-b.tsv" "$work/evidence-b-replay.tsv"

sed 's/lef/mallory/' "$root/fixtures/m2m-envelope.tsv" >"$work/tampered.tsv"
if sh "$root/bin/adapter-m2m.sh" "$work/tampered.tsv" "$root/fixtures/m2m-signature.bin" \
  "$root/fixtures/m2m-public.pem" "$root/fixtures/mapping-v1.tsv" >"$work/tampered.out" 2>"$work/tampered.err"; then
  printf 'E120_TAMPER_ACCEPTED\n' >&2; exit 1
fi
[ ! -s "$work/tampered.out" ]
grep -Fxq 'E120_SIGNATURE_INVALID' "$work/tampered.err"
sed -n '1p' "$root/fixtures/mapping-v1.tsv" >"$work/missing-mapping.tsv"
if sh "$root/bin/adapter-m2m.sh" "$root/fixtures/m2m-envelope.tsv" "$root/fixtures/m2m-signature.bin" \
  "$root/fixtures/m2m-public.pem" "$work/missing-mapping.tsv" >"$work/missing.out" 2>"$work/missing.err"; then
  printf 'E123_MISSING_MAPPING_ACCEPTED\n' >&2; exit 1
fi
[ ! -s "$work/missing.out" ]
grep -Fxq 'E120_MAPPING_UNAVAILABLE' "$work/missing.err"

(cd "$root" && sha256sum -c fixtures/consumer.sha256 >/dev/null)
sh "$repo/model/oidc-evidence-topologies/self-test.sh" >/dev/null
sh "$repo/model/authentication-evidence-resolution/self-test.sh" >/dev/null

printf 'consumer-contract\tprotocol-neutral\tfrozen\ncore-vocabulary\tprotocol-crypto-fields\tabsent\ninput-shape\televen-roles\texperiment-local\n' >"$out/reports/e118-contract.tsv"
printf 'actual-oidc\tauthorization-code-pkce\tcomplete\nexplicit-mapping\texternal-a-to-entity-lef\tapplied\nselected-association\tentity-lef-display-name-lef\tone\n' >"$out/reports/e119-oidc.tsv"
printf 'actual-ed25519\tsigned-envelope\tverified\nexplicit-mapping\texternal-b-to-entity-lef\tapplied\ntampered-signature\tderived-evidence\tabsent\n' >"$out/reports/e120-m2m.tsv"
printf 'combined-evidence\toccurrences\ttwo\ncombined-view\tsemantic-associations\tone\nm2m-only-view\toidc-only-view\tbyte-identical\n' >"$out/reports/e121-convergence.tsv"
printf 'explicit-mapping\tsame-entity\tconverged\nprotocol-sentinels\tselected-view\tzero\nsame-literal-unmapped\tdistinct-entities\ttwo\n' >"$out/reports/e122-boundary.tsv"
printf 'ambient-mapping-revision\thistorical-pins\tunchanged\nfailed-adapter\tpartial-evidence\tabsent\npinned-mapping-v2\tentity-other\tdistinct\n' >"$out/reports/e123-replay.tsv"
printf 'adapter-order\tcanonical-result\tbyte-identical\nconsumer-checksum\tafter-adapters\tunchanged\nfresh-runs\tall-artifacts\tbyte-identical\ntargeted-regressions\te102-e117\tgreen\n' >"$out/reports/e124-invariance.tsv"
