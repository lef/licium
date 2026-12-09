#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual three-flat plus three-SQLite distribution session verifier
# SPEC: specs/contract.md
# Description:actual three-flat plus three-SQLite distribution session verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu

case $# in
    1) mutation=none ;;
    2) mutation=$2 ;;
    *) printf 'E191_MIXED_USAGE\n' >&2; exit 64 ;;
esac
case $mutation in none|ST34|ST41) ;; *) printf 'E191_MIXED_MUTATION_UNSUPPORTED %s\n' "$mutation" >&2; exit 64 ;; esac
work=$1
[ ! -e "$work" ] || { printf 'E191_MIXED_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
mkdir -p "$work/stores" "$work/transfer" "$work/final"
tab=$(printf '\t')

sh "$bin/verify-protocol-integration.sh" "$work/protocol-bound" >/dev/null
awk -F '\t' 'BEGIN{OFS="\t"}
 FILENAME==ARGV[1]&&FNR==1{next}
 FILENAME==ARGV[1]{mapped[$2 SUBSEP $4 SUBSEP $6]=$3;binding[$2 SUBSEP $4 SUBSEP $6]=$5;next}
 FILENAME==ARGV[2]&&FNR==1{print;next}
 FILENAME==ARGV[2]&&$1!="observation"{print;next}
 FILENAME==ARGV[2]{key=$2 SUBSEP $7 SUBSEP $8;if(!(key in mapped)||binding[key]=="")exit 41;used[key]++;print $1,$2,mapped[key],$4,$5,$6,$7,$8}
 END{for(k in mapped){n++;if(used[k]!=1)exit 42}if(n!=2)exit 43}' \
 "$work/protocol-bound/e191-protocol-integration.tsv" "$component/fixtures/distribution-payload.tsv" >"$work/session-payload.tsv"
cmp "$component/fixtures/distribution-payload.tsv" "$work/session-payload.tsv"

backend_of() { awk -F '\t' -v p="$1" 'NR>1&&$1==p{print $2;found=1}END{if(!found)exit 1}' "$component/fixtures/peers.tsv"; }
domain_of() { awk -F '\t' -v p="$1" 'NR>1&&$1==p{print $3;found=1}END{if(!found)exit 1}' "$component/fixtures/peers.tsv"; }
store_base() { printf '%s/stores/%s/%s' "$work" "$1" "$2"; }

normalize_input() {
    input=$1 output=$2
    if [ "$mutation" = ST34 ]; then
        awk -F '\t' 'BEGIN{OFS="\t"}{$8=($1=="observation"?"collapsed-observation-provenance":$8);print}' "$input" | LC_ALL=C sort -u >"$output"
    else
        LC_ALL=C sort -u "$input" >"$output"
    fi
}

init_store() {
    direction=$1 peer=$2 backend=$3
    base=$(store_base "$direction" "$peer")
    mkdir -p "$base"
    awk -F '\t' -v p="$peer" 'NR>1&&$6==p' "$work/session-payload.tsv" >"$work/transfer/seed.tsv"
    normalize_input "$work/transfer/seed.tsv" "$work/transfer/seed.normalized.tsv"
    if [ "$backend" = flat-file ]; then
        cp "$work/transfer/seed.normalized.tsv" "$base/state.tsv"
    else
        db=$base/state.sqlite
        sqlite3 "$db" 'CREATE TABLE state(kind TEXT,record_id TEXT,payload_ref TEXT,parent_refs TEXT,accepted TEXT,initial_peer TEXT,occurrence_id TEXT,provenance_ref TEXT,PRIMARY KEY(kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,provenance_ref));'
        sqlite3 "$db" <<EOF
.mode tabs
.import '$work/transfer/seed.normalized.tsv' state
EOF
    fi
}

export_store() {
    direction=$1 peer=$2 output=$3
    backend=$(backend_of "$peer")
    base=$(store_base "$direction" "$peer")
    if [ "$backend" = flat-file ]; then LC_ALL=C sort "$base/state.tsv" >"$output"
    else sqlite3 -noheader -tabs "$base/state.sqlite" 'SELECT kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,provenance_ref FROM state ORDER BY kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,provenance_ref' >"$output"
    fi
}

import_store() {
    direction=$1 peer=$2 input=$3
    backend=$(backend_of "$peer")
    base=$(store_base "$direction" "$peer")
    normalize_input "$input" "$work/transfer/import.normalized.tsv"
    if [ "$backend" = flat-file ]; then
        { awk '1' "$base/state.tsv"; awk '1' "$work/transfer/import.normalized.tsv"; } | LC_ALL=C sort -u >"$base/state.stage"
        mv "$base/state.stage" "$base/state.tsv"
    else
        db=$base/state.sqlite
        sqlite3 "$db" <<EOF
CREATE TEMP TABLE incoming(kind TEXT,record_id TEXT,payload_ref TEXT,parent_refs TEXT,accepted TEXT,initial_peer TEXT,occurrence_id TEXT,provenance_ref TEXT);
.mode tabs
.import '$work/transfer/import.normalized.tsv' incoming
INSERT OR IGNORE INTO state SELECT * FROM incoming;
DROP TABLE incoming;
EOF
    fi
}

deliver_round() {
    direction=$1
    awk -F '\t' -v d="$direction" 'NR>1&&$1==d{print}' "$component/fixtures/asymmetric-edges.tsv" | LC_ALL=C sort -t "$tab" -k2,2n |
    while IFS="$tab" read -r _direction ordinal from to; do
        if [ "$mutation" = ST41 ] && [ "$direction" = forward ] && [ "$ordinal" = 1 ]; then continue; fi
        [ "$(domain_of "$from")" = "$(domain_of "$to")" ] || continue
        export_store "$direction" "$from" "$work/transfer/export.tsv"
        import_store "$direction" "$to" "$work/transfer/export.tsv"
    done
}

printf 'trace_kind\tdirection\tordinal\tfrom_peer\tto_peer\tkind\trecord_id\toccurrence_id\tprovenance_ref\n' >"$work/e191-delivery-trace.tsv"
awk -F '\t' 'BEGIN{OFS="\t"}NR>1{print "edge",$1,$2,$3,$4,"-","-","-","-"}' "$component/fixtures/asymmetric-edges.tsv" | LC_ALL=C sort -t "$tab" -k2,2 -k3,3n >>"$work/e191-delivery-trace.tsv"
awk -F '\t' 'BEGIN{OFS="\t"}NR>1{print $6,$1,$2,$7,$8}' "$work/session-payload.tsv" | LC_ALL=C sort | awk -F '\t' 'BEGIN{OFS="\t"}{print "initial","-",NR,$1,$1,$2,$3,$4,$5}' >>"$work/e191-delivery-trace.tsv"

printf 'direction\tpeer_id\tbackend\tcandidate_count\troot_count\tpublication_count\thead_count\tverified_result_count\tobservation_occurrence_count\ttotal_occurrence_count\ttotal_provenance_count\tinventory_digest\n' >"$work/e191-peer-state.tsv"
for direction in forward reverse; do
    while IFS="$tab" read -r peer backend _domain; do
        [ "$peer" = peer_id ] && continue
        init_store "$direction" "$peer" "$backend"
    done <"$component/fixtures/peers.tsv"
    round=0
    while [ "$round" -lt 6 ]; do round=$((round + 1)); deliver_round "$direction"; done
    before=$work/duplicate-before-$direction.tsv
    : >"$before"
    while IFS="$tab" read -r peer _backend _domain; do
        [ "$peer" = peer_id ] && continue
        export_store "$direction" "$peer" "$work/final/$direction-$peer.tsv"
        sha256sum "$work/final/$direction-$peer.tsv" | awk -v p="$peer" '{print p "\t" $1}' >>"$before"
    done <"$component/fixtures/peers.tsv"
    deliver_round "$direction"
    while IFS="$tab" read -r peer backend _domain; do
        [ "$peer" = peer_id ] && continue
        state=$work/final/$direction-$peer.tsv
        export_store "$direction" "$peer" "$work/transfer/after-replay.tsv"
        cmp "$state" "$work/transfer/after-replay.tsv"
        candidates=$(awk -F '\t' '$1=="candidate"{n++}END{print n+0}' "$state")
        roots=$(awk -F '\t' '$1=="root"{n++}END{print n+0}' "$state")
        publications=$(awk -F '\t' '$1=="publication"{n++}END{print n+0}' "$state")
        results=$(awk -F '\t' '$1=="result"&&$5==1{n++}END{print n+0}' "$state")
        observations=$(awk -F '\t' '$1=="observation"{n++}END{print n+0}' "$state")
        occurrences=$(awk -F '\t' '!seen[$7]++{n++}END{print n+0}' "$state")
        provenance=$(awk -F '\t' '!seen[$8]++{n++}END{print n+0}' "$state")
        heads=$(awk -F '\t' '
          $1=="root"{parent[$2]=$4;root[$2]=1}
          $1=="publication"&&$5==1{accepted[$3]=1}
          function ancestor(child,target,p,n,i){n=split(parent[child],p,",");for(i=1;i<=n;i++){if(p[i]==target)return 1;if(p[i]!="-"&&ancestor(p[i],target))return 1}return 0}
          END{for(r in root)if(accepted[r]){h=1;for(q in root)if(q!=r&&accepted[q]&&ancestor(q,r))h=0;if(h)n++}print n+0}' "$state")
        digest=$(sha256sum "$state" | awk '{print $1}')
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$direction" "$peer" "$backend" "$candidates" "$roots" "$publications" "$heads" "$results" "$observations" "$occurrences" "$provenance" "$digest" >>"$work/e191-peer-state.tsv"
    done <"$component/fixtures/peers.tsv"
done

if [ "$mutation" = ST34 ]; then
    awk -F '\t' 'NR>1&&$11<30{n++}END{exit n!=12}' "$work/e191-peer-state.tsv"
    printf 'E191_ST34_PROVENANCE_COLLAPSE_DETECTED peers=12\n'
    exit 0
fi
if [ "$mutation" = ST41 ]; then
    awk -F '\t' 'NR>1&&($4<6||$5<8||$6<13||$10<30){n++}END{exit n==0}' "$work/e191-peer-state.tsv"
    printf 'E191_ST41_REQUIRED_DELIVERY_OMISSION_DETECTED\n'
    exit 0
fi
sh "$bin/assert.sh" "$component/expected/e191-delivery-trace.tsv" "$work/e191-delivery-trace.tsv"
sh "$bin/assert.sh" "$component/expected/e191-peer-state.tsv" "$work/e191-peer-state.tsv"
printf 'E191_MIXED_BACKEND_CONVERGENCE_VALID peers=6 flat=3 sqlite=3 directions=2 payloads=30 duplicate_replay_unchanged=1\n'
