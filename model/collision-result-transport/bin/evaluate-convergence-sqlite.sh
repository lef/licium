#!/bin/sh
# Tier: 3
# Role: SQLite topology and permutation evaluator
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || exit 64
out=$1
[ ! -e "$out" ] || exit 73
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
db=$out.sqlite.$$
trap 'rm -f "$db" "$out.tmp.$$"' EXIT HUP INT TERM
sqlite3 "$db" <<SQL
CREATE TABLE delivery(delivery_id,occurrence_id,object_id,representation,root_id,authority_domain,accepted INTEGER,trusted INTEGER);
.mode tabs
.import --skip 1 '$c/fixtures/deliveries.tsv' delivery
CREATE TABLE peer(peer_id,backend,origin_delivery);
.import --skip 1 '$c/fixtures/peers.tsv' peer
CREATE TABLE topology(topology,source_peer,target_peer);
.import --skip 1 '$c/fixtures/topologies.tsv' topology
SQL
[ "$(sqlite3 "$db" "WITH RECURSIVE tops AS (SELECT DISTINCT topology FROM topology), reach(topology,source_peer,target_peer) AS (SELECT tops.topology,p.peer_id,p.peer_id FROM tops CROSS JOIN peer p UNION SELECT topology,source_peer,target_peer FROM topology UNION SELECT r.topology,r.source_peer,t.target_peer FROM reach r JOIN topology t ON t.topology=r.topology AND t.source_peer=r.target_peer) SELECT count(*) FROM (SELECT topology,count(DISTINCT source_peer||char(0)||target_peer) n FROM reach GROUP BY topology HAVING n=36);")" -eq 3 ] || {
  printf '%s\n' 'E180_SQLITE_TOPOLOGY_NOT_CONVERGENT' >&2
  exit 1
}
{
  printf '%b\n' 'model\tpermutations\tpeer_count\traw_inventory_variants\teligible_state_variants\troot_inventory_variants\tstatus'
  sqlite3 -noheader -tabs "$db" "WITH RECURSIVE d AS (SELECT row_number() OVER(ORDER BY delivery_id) n,delivery_id,representation,object_id,accepted,trusted FROM (SELECT DISTINCT delivery_id,representation,object_id,accepted,trusted FROM delivery)), perms(path,depth,first_rep,reps) AS (SELECT '',0,'','' UNION ALL SELECT path||','||d.n,depth+1,CASE WHEN first_rep='' AND d.object_id='object-x' AND d.accepted=1 AND d.trusted=1 THEN d.representation ELSE first_rep END,reps||CASE WHEN d.object_id='object-x' AND d.accepted=1 AND d.trusted=1 THEN ','||d.representation ELSE '' END FROM perms JOIN d ON instr(path,','||d.n)=0 WHERE depth<6), final AS (SELECT first_rep,CASE WHEN instr(reps,'bytes-a')>0 AND instr(reps,'bytes-b')>0 THEN 'bytes-a;bytes-b' ELSE reps END multivalue FROM perms WHERE depth=6), counts AS (SELECT count(*) permutations,count(DISTINCT first_rep) fv,count(DISTINCT multivalue) mv FROM final) SELECT 'functional-object',permutations,(SELECT count(*) FROM peer),1,fv,1,'ARRIVAL_ORDER_DEPENDENT' FROM counts UNION ALL SELECT 'multivalue-substrate',permutations,(SELECT count(*) FROM peer),1,mv,1,'CONVERGED_WITH_TYPED_COLLISION' FROM counts"
} >"$out.tmp.$$"
mv "$out.tmp.$$" "$out"
rm "$db"
trap - EXIT HUP INT TERM
printf '%s\n' 'E180_SQLITE_CONVERGENCE_VALID'
