#!/bin/sh
# Tier: 3
# Role: actual three flat-file plus three SQLite peer Repository sync
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e180-mixed.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
tab=$(printf '\t')

backend() { awk -F '\t' -v p="$1" '$1==p{print $2}' "$c/fixtures/peers.tsv"; }
peer_number() { awk -F '\t' -v p="$1" 'NR>1{n++;if($1==p)print n}' "$c/fixtures/peers.tsv"; }
origin() { awk -F '\t' -v p="$1" '$1==p{print $3}' "$c/fixtures/peers.tsv"; }

init_peer() {
  p=$1
  n=$(peer_number "$p")
  mkdir -p "$work/$p"
  if [ "$(backend "$p")" = sqlite ]; then
    sqlite3 "$work/$p/state.db" 'CREATE TABLE delivery(row UNIQUE);CREATE TABLE root(row UNIQUE);CREATE TABLE publication(row UNIQUE);'
  else
    : >"$work/$p/delivery.tsv"
    : >"$work/$p/root.tsv"
    : >"$work/$p/publication.tsv"
  fi
  awk -F '\t' -v d="$(origin "$p")" 'NR>1&&$1==d&&!seen++{print}' "$c/fixtures/deliveries.tsv" | ingest_relation "$p" delivery
  awk -F '\t' -v n="$n" 'NR>1&&((NR-2)%6)+1==n{print}' "$c/fixtures/roots.tsv" | ingest_relation "$p" root
  awk -F '\t' -v n="$n" 'NR>1&&((NR-2)%6)+1==n{print}' "$c/fixtures/publications.tsv" | ingest_relation "$p" publication
}

has_row() {
  p=$1 relation=$2 row=$3
  if [ "$(backend "$p")" = sqlite ]; then
    escaped=$(printf '%s' "$row" | sed "s/'/''/g")
    [ "$(sqlite3 "$work/$p/state.db" "SELECT count(*) FROM $relation WHERE row='$escaped';")" -eq 1 ]
  else
    awk -v row="$row" '$0==row{ok=1}END{exit !ok}' "$work/$p/$relation.tsv"
  fi
}

ingest_relation() {
  p=$1 relation=$2
  while IFS= read -r row; do
    [ -n "$row" ] || continue
    has_row "$p" "$relation" "$row" && continue
    if [ "$(backend "$p")" = sqlite ]; then
      escaped=$(printf '%s' "$row" | sed "s/'/''/g")
      sqlite3 "$work/$p/state.db" "INSERT INTO $relation(row) VALUES('$escaped');"
    else
      printf '%s\n' "$row" >>"$work/$p/$relation.tsv"
    fi
  done
}

export_relation() {
  p=$1 relation=$2
  if [ "$(backend "$p")" = sqlite ]; then
    sqlite3 -noheader -tabs "$work/$p/state.db" "SELECT row FROM $relation ORDER BY row;"
  else
    LC_ALL=C sort -u "$work/$p/$relation.tsv"
  fi
}

sync_edge() {
  source=$1 target=$2
  for relation in delivery root publication; do
    export_relation "$source" "$relation" | ingest_relation "$target" "$relation"
  done
}

sync_topology_round() {
  selected_topology=$1
  selected_direction=$2
  while IFS="$tab" read -r t source target; do
    [ "$t" = topology ] && continue
    [ "$t" = "$selected_topology" ] || continue
    if [ "$selected_direction" = reverse ]; then
      sync_edge "$target" "$source"
    else
      sync_edge "$source" "$target"
    fi
  done <"$c/fixtures/topologies.tsv"
}

repository_digest() {
  peer=$1
  for relation in delivery root publication; do
    export_relation "$peer" "$relation"
  done | sha256sum | awk '{print $1}'
}

for topology in asymmetric ring star; do
  for direction in forward reverse; do
    for p in peer-a peer-b peer-c peer-d peer-e peer-f; do init_peer "$p"; done
    round=0
    while [ "$round" -lt 12 ]; do
      sync_topology_round "$topology" "$direction"
      round=$((round + 1))
    done
    awk -F '\t' 'NR>1&&!seen[$1]++{print}' "$c/fixtures/deliveries.tsv" | LC_ALL=C sort >"$work/expected-delivery"
    awk -F '\t' 'NR>1{print}' "$c/fixtures/roots.tsv" | LC_ALL=C sort -u >"$work/expected-root"
    awk -F '\t' 'NR>1{print}' "$c/fixtures/publications.tsv" | LC_ALL=C sort -u >"$work/expected-publication"
    for p in peer-a peer-b peer-c peer-d peer-e peer-f; do
      export_relation "$p" delivery >"$work/actual-delivery"
      export_relation "$p" root >"$work/actual-root"
      export_relation "$p" publication >"$work/actual-publication"
      cmp "$work/expected-delivery" "$work/actual-delivery"
      cmp "$work/expected-root" "$work/actual-root"
      cmp "$work/expected-publication" "$work/actual-publication"
      [ "$(export_relation "$p" delivery | awk -F '\t' '$3=="object-x"&&$7==1&&$8==1{v[$4]=1}END{for(x in v)n++;print n+0}')" -eq 2 ]
      fixture=$work/$p-fixture
      cp -R "$c/fixtures" "$fixture"
      { head -n 1 "$c/fixtures/roots.tsv"; export_relation "$p" root; } >"$fixture/roots.tsv"
      { head -n 1 "$c/fixtures/publications.tsv"; export_relation "$p" publication; } >"$fixture/publications.tsv"
      LICIUM_FIXTURE_DIR=$fixture "$c/bin/evaluate-posix.sh" "$work/$p-evaluated" >/dev/null
      cmp "$c/expected/headset.tsv" "$work/$p-evaluated/headset.tsv"
      repository_digest "$p" >"$work/$p-before-resume.digest"
    done
    # Resume from persisted terminal stores and replay every edge.  The
    # duplicate deliveries must be idempotent and terminal bytes unchanged.
    round=0
    while [ "$round" -lt 12 ]; do
      sync_topology_round "$topology" "$direction"
      round=$((round + 1))
    done
    for p in peer-a peer-b peer-c peer-d peer-e peer-f; do
      repository_digest "$p" >"$work/$p-after-resume.digest"
      cmp "$work/$p-before-resume.digest" "$work/$p-after-resume.digest"
    done
    printf 'topology=%s direction=%s peers=6 deliveries=6 roots=8 publications=13 multivalue_variants=1 headset_variants=1 duplicate_idempotent=1 resume_unchanged=1\n' "$topology" "$direction"
    for p in peer-a peer-b peer-c peer-d peer-e peer-f; do rm -rf "${work:?}/$p" "${work:?}/$p-fixture" "${work:?}/$p-evaluated"; done
  done
done
printf '%s\n' 'E180_MIXED_BACKEND_CONVERGENCE_VALID topologies=3 directions=2 peers=6 flat=3 sqlite=3 roots=8 publications=13 headset_variants=1 duplicate_idempotent=1 resume_unchanged=1'
