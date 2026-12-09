#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: execute E111-E117 placement, Sync, ancestry, replay, and materialization scenarios
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
backend="$repo/model/six-peer-conflict/bin/backend.sh"
sync="$repo/model/filesystem-sync-contract/bin/sync.sh"
producer="$root/bin/producer.sh"; consumer="$root/bin/consumer.sh"; evaluate="$root/bin/evaluate.sh"
out=$1
[ ! -e "$out" ] || { printf 'E111_E117_OUTPUT_EXISTS\n' >&2; exit 1; }
mkdir -p "$out/reports" "$out/work"
work=$out/work
placement="$root/fixtures/placement.tsv"; placement_request="$root/fixtures/placement-request.tsv"
normalize() { awk -F '\t' '$1=="accepted" { print $1 ":" $2 ":" $3 ":" $4; next } { print $2 }'; }
request_from_row() { printf '%s\n' "$1" | cut -f 2-8; }

# E111 identity and collision.
sh "$backend" init "$work/identity" flatfile
sh "$backend" ingest "$work/identity" "$placement"
count_before=$(sh "$backend" count "$work/identity")
sh "$backend" ingest "$work/identity" "$placement"
[ "$(sh "$backend" count "$work/identity")" -eq "$count_before" ]
[ "$(awk -F '\t' '$2=="evidence" && $3=="alice" && $5=="aal2" { n++ } END { print n+0 }' "$placement")" -eq 2 ]
! awk -F '\t' '$2=="token" || $2=="result" { found=1 } END { exit found ? 0 : 1 }' "$placement"
! grep -Eiq 'id_token|access_token|refresh_token|cookie|nonce|credential-secret' "$placement"
awk -F '\t' -v OFS='\t' '$1=="ev-p1" { $5="aal3" } { print }' "$placement" >"$work/collision.tsv"
if sh "$backend" ingest "$work/identity" "$work/collision.tsv" >"$work/collision.out" 2>"$work/collision.err"; then exit 1; fi
grep -q '^E75_OBJECT_ID_COLLISION' "$work/collision.err"
{
    printf 'different-occurrence\tsame-payload\tretained-two\n'
    printf 'role-separation\tevidence-token-result\tdistinct\n'
    printf 'same-occurrence\tsame-bytes\tidempotent\n'
    printf 'same-ref\tdifferent-bytes\tEVIDENCE_OBJECT_COLLISION\n'
} >"$out/reports/e111-identity.tsv"

# E112 closure mutations.
sh "$evaluate" "$placement" "$placement_request" >"$work/complete.out"
grep -q '^accepted' "$work/complete.out"
awk -F '\t' '$1!="bind-a"' "$placement" >"$work/missing-binding.tsv"
awk -F '\t' '$1!="prov-p1"' "$placement" >"$work/missing-member.tsv"
printf 'no-root\tdef-single\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$work/missing-root.req"
printf 'zz-root-placement\tdef-other\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$work/pin.req"
for pair in "missing-binding:$work/missing-binding.tsv:$placement_request:EVIDENCE_CLOSURE_INCOMPLETE" "missing-member:$work/missing-member.tsv:$placement_request:EVIDENCE_CLOSURE_INCOMPLETE" "missing-root:$placement:$work/missing-root.req:EVIDENCE_REF_UNAVAILABLE" "pin-mismatch:$placement:$work/pin.req:EVIDENCE_PIN_MISMATCH"; do
    name=${pair%%:*}; rest=${pair#*:}; objects=${rest%%:*}; rest=${rest#*:}; request=${rest%%:*}; expected=${rest##*:}
    sh "$evaluate" "$objects" "$request" >"$work/$name.out"; grep -Fqx "rejected	$expected" "$work/$name.out"
done
{
    printf 'complete\tall-required-refs\taccepted\n'
    printf 'missing-binding\tclosure\tEVIDENCE_CLOSURE_INCOMPLETE\n'
    printf 'missing-member\tclosure\tEVIDENCE_CLOSURE_INCOMPLETE\n'
    printf 'missing-root\tresolution\tEVIDENCE_REF_UNAVAILABLE\n'
    printf 'pin-mismatch\tclosure\tEVIDENCE_PIN_MISMATCH\n'
} >"$out/reports/e112-closure.tsv"

# E113 placement equivalence through separate consumer invocations.
sh "$consumer" inline "$placement" "$placement_request" >"$work/inline.full"
normalize <"$work/inline.full" >"$work/inline.norm"
cksum "$placement" >"$work/inline-before.cksum"
sh "$consumer" inline "$placement" "$placement_request" >/dev/null
cksum "$placement" >"$work/inline-after.cksum"
cmp "$work/inline-before.cksum" "$work/inline-after.cksum"
sh "$producer" transient "$placement" "$work/transient" evidence-placement
cksum "$work/transient/evidence-placement.tsv" >"$work/transient-before.cksum"
sh "$consumer" transient "$work/transient" evidence-placement "$placement_request" >"$work/transient.full"
normalize <"$work/transient.full" >"$work/transient.norm"
cksum "$work/transient/evidence-placement.tsv" >"$work/transient-after.cksum"
cmp "$work/transient-before.cksum" "$work/transient-after.cksum"
sh "$producer" repository "$placement" "$work/repository-placement" flatfile
sh "$consumer" repository "$work/repository-placement" "$placement_request" >"$work/repository.full"
normalize <"$work/repository.full" >"$work/repository.norm"
cmp "$work/inline.full" "$work/transient.full"; cmp "$work/inline.full" "$work/repository.full"
cmp "$work/inline.norm" "$work/transient.norm"; cmp "$work/inline.norm" "$work/repository.norm"
placement_result=$(sed -n '1p' "$work/inline.norm")
{
    printf 'inline\tresult\t%s\n' "$placement_result"
    printf 'repository\tresult\t%s\n' "$placement_result"
    printf 'transient-ref\tresult\t%s\n' "$placement_result"
} | LC_ALL=C sort >"$out/reports/e113-placement.tsv"

# E114 independent producer/consumer Repository processes and existing Sync.
sync_direction() {
    label=$1 producer_kind=$2 consumer_kind=$3 partial_mode=$4
    p="$work/$label-producer"; c="$work/$label-consumer"
    sh "$producer" repository "$placement" "$p" "$producer_kind"
    sh "$backend" init "$c" "$consumer_kind"
    if [ "$partial_mode" = pre ]; then sh "$consumer" repository "$c" "$placement_request" | normalize >"$work/$label-pre.norm"; fi
    sh "$sync" cut "$p" "$work/$label-p-cut" "$label-p"
    sh "$sync" cut "$c" "$work/$label-c-cut" "$label-c"
    sh "$sync" plan "$work/$label-p-cut" "$work/$label-c-cut" "$work/$label-session" producer consumer
    if [ "$partial_mode" = partial ]; then
        sh "$sync" transfer "$work/$label-session" "$c" 1 reverse
        sh "$consumer" repository "$c" "$placement_request" | normalize >"$work/$label-partial.norm"
    fi
    sh "$sync" transfer "$work/$label-session" "$c" all normal
    [ "$(sh "$sync" status "$work/$label-session" | cut -f 1)" = complete ]
    sh "$consumer" repository "$c" "$placement_request" | normalize >"$work/$label-complete.norm"
}
sync_direction flatfile-to-sqlite flatfile sqlite partial
sync_direction sqlite-to-flatfile sqlite flatfile pre
grep -Fxq EVIDENCE_CLOSURE_INCOMPLETE "$work/flatfile-to-sqlite-partial.norm"
grep -Fxq EVIDENCE_REF_UNAVAILABLE "$work/sqlite-to-flatfile-pre.norm"
{
    printf 'flatfile-to-sqlite\tcomplete\t%s\n' "$(sed -n '1p' "$work/flatfile-to-sqlite-complete.norm")"
    printf 'flatfile-to-sqlite\tpartial\tEVIDENCE_CLOSURE_INCOMPLETE\n'
    printf 'sqlite-to-flatfile\tcomplete\t%s\n' "$(sed -n '1p' "$work/sqlite-to-flatfile-complete.norm")"
    printf 'sqlite-to-flatfile\tpre-transfer\tEVIDENCE_REF_UNAVAILABLE\n'
} >"$out/reports/e114-process-sync.tsv"

# E115 ancestry, diamond, and pinned replay.
ancestry="$root/fixtures/ancestry.tsv"
while IFS= read -r row; do
    name=$(printf '%s\n' "$row" | cut -f 1); request_from_row "$row" >"$work/$name.req"
    sh "$evaluate" "$ancestry" "$work/$name.req" >"$work/$name.out"
done <"$root/fixtures/ancestry-requests.tsv"
grep -q '^accepted' "$work/chain.out"; grep -q '^accepted' "$work/diamond.out"
grep -Fqx 'rejected	EVIDENCE_ANCESTRY_CYCLE' "$work/cycle.out"
grep -Fqx 'rejected	EVIDENCE_SEMANTIC_LIMIT' "$work/limit.out"
grep -Fqx 'rejected	EVIDENCE_CLOSURE_INCOMPLETE' "$work/missing-parent.out"
[ "$(awk -F '\t' '$1=="ev-da" { n++ } END { print n+0 }' "$ancestry")" -eq 1 ]
awk -F '\t' '$1=="ev-dt" && $8=="ev-dl,ev-dr" { top=1 } $1=="ev-dl" && $8=="ev-da" { left=1 } $1=="ev-dr" && $8=="ev-da" { right=1 } END { exit top && left && right ? 0 : 1 }' "$ancestry"
cp "$ancestry" "$work/ancestry-advanced.tsv"
printf 'ambient-new\tfact\talice\trole\tadmin\t-\t-\t-\t-\t-\n' >>"$work/ancestry-advanced.tsv"
printf 'trust-v2\ttrust-revision\t-\t-\t-\t-\t-\t-\t-\ttf-v2\n' >>"$work/ancestry-advanced.tsv"
printf 'zz-ambient-root\troot\tevidence\t-\t-\t-\t-\troot-chain\tambient-new,trust-v2\t-\n' >>"$work/ancestry-advanced.tsv"
sh "$evaluate" "$work/ancestry-advanced.tsv" "$work/chain.req" >"$work/historical.out"
cmp "$work/chain.out" "$work/historical.out"
{
    printf 'chain\tancestry\taccepted\n'
    printf 'cycle\tancestry\tEVIDENCE_ANCESTRY_CYCLE\n'
    printf 'diamond\tshared-ancestor\tapplied-once-paths-preserved\n'
    printf 'historical\tambient-advanced\treplay-identical\n'
    printf 'limit\tancestry\tEVIDENCE_SEMANTIC_LIMIT\n'
    printf 'missing-parent\tancestry\tEVIDENCE_CLOSURE_INCOMPLETE\n'
} >"$out/reports/e115-ancestry-replay.tsv"

# E116 Definition-relative independence.
independence="$root/fixtures/independence.tsv"
while IFS= read -r row; do
    name=$(printf '%s\n' "$row" | cut -f 1); request_from_row "$row" >"$work/$name.req"
    sh "$evaluate" "$independence" "$work/$name.req" >"$work/$name.out"
done <"$root/fixtures/independence-requests.tsv"
grep -q '^accepted' "$work/distinct-authority-different.out"
grep -Fqx 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED' "$work/distinct-authority-same.out"
grep -q '^accepted' "$work/distinct-binding-different.out"
grep -Fqx 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED' "$work/distinct-binding-same.out"
grep -q '^accepted' "$work/distinct-occurrence-different.out"
grep -Fqx 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED' "$work/distinct-occurrence-relay.out"
[ "$(awk -F '\t' '$4=="origin-root" { root[$5]=1 } END { for (id in root) n++; print n+0 }' "$independence")" -eq 2 ]
printf 'root-occurrence-relay\tdef-binding\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$work/relay-binding.req"
printf 'root-occurrence-relay\tdef-authority\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$work/relay-authority.req"
printf 'root-binding-distinct\tdef-authority\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$work/binding-pair-authority.req"
sh "$evaluate" "$independence" "$work/relay-binding.req" >"$work/relay-binding.out"
sh "$evaluate" "$independence" "$work/relay-authority.req" >"$work/relay-authority.out"
sh "$evaluate" "$independence" "$work/binding-pair-authority.req" >"$work/binding-pair-authority.out"
grep -q '^accepted' "$work/relay-binding.out"
grep -q '^accepted' "$work/relay-authority.out"
grep -Fqx 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED' "$work/binding-pair-authority.out"
{
    printf 'distinct-authority\tdifferent-authorities\taccepted\n'
    printf 'distinct-authority\tsame-authority\tEVIDENCE_INDEPENDENCE_UNSATISFIED\n'
    printf 'distinct-binding\tdifferent-bindings\taccepted\n'
    printf 'distinct-binding\tsame-binding\tEVIDENCE_INDEPENDENCE_UNSATISFIED\n'
    printf 'distinct-occurrence\tdifferent-occurrences\taccepted\n'
    printf 'distinct-occurrence\trelayed-same-event\tEVIDENCE_INDEPENDENCE_UNSATISFIED\n'
    printf 'distinct-root-only\trelayed-same-event\tmutant-rejected\n'
} >"$out/reports/e116-independence.tsv"

# E117 write axes: consumer reads leave stores byte-identical; explicit writes remain separate.
sh "$backend" export "$work/repository-placement" >"$work/repo-before.tsv"
sh "$consumer" repository "$work/repository-placement" "$placement_request" >/dev/null
sh "$consumer" repository "$work/repository-placement" "$placement_request" >/dev/null
sh "$backend" export "$work/repository-placement" >"$work/repo-after.tsv"
cmp "$work/repo-before.tsv" "$work/repo-after.tsv"
source_count=$(awk -F '\t' '$2=="evidence" { n++ } END { print n+0 }' "$work/repo-after.tsv")
[ "$source_count" -gt 0 ]
printf 'result-1\tresult\talice\tdisposition\taccepted\trequest-result-1\tzz-root-placement\tdef-single,profile-auth,context-login,trust-v1,time-t1,req-aal1\t-\tsingle\n' >"$work/result.tsv"
sh "$backend" ingest "$work/repository-placement" "$work/result.tsv"
[ "$(sh "$backend" export "$work/repository-placement" | awk -F '\t' '$2=="result" { n++ } END { print n+0 }')" -eq 1 ]
[ "$(sh "$backend" export "$work/repository-placement" | awk -F '\t' '$2=="transition" || $2=="observation" { n++ } END { print n+0 }')" -eq 0 ]
{
    printf 'explicit-result\tstate-result-observation\t0-1-0\n'
    printf 'inline-evaluate\tstate-result-observation\t0-0-0\n'
    printf 'repository-evaluate\tstate-result-observation\t0-0-0\n'
    printf 'repository-source-ingest\tsource-result-observation\tpositive-0-0\n'
    printf 'transient-evaluate\tstate-result-observation\t0-0-0\n'
} >"$out/reports/e117-materialization.tsv"

if grep -Eiq 'forbidden-secret|id_token|access_token|refresh_token|cookie|nonce|credential-secret' "$out"/reports/*.tsv "$work"/*.full; then exit 1; fi
rm -rf "$work"
printf 'E111_E117_SCENARIOS_VALID\n'
