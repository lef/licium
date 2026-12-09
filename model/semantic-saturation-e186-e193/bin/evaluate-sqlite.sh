#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: independent SQLite semantic evaluator
# SPEC: specs/contract.md
# Description:independent SQLite semantic evaluator
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
# size-exception: independent relational implementation keeps the complete semantic boundary auditable in one executable.
set -eu

[ "$#" -eq 1 ] || { printf 'E186_SQLITE_USAGE\n' >&2; exit 64; }
out=$1
[ ! -e "$out" ] || { printf 'E186_SQLITE_OUT_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$component/fixtures}
mutation=${LICIUM_MUTATION:-none}
scope=${LICIUM_EVALUATION_SCOPE:-all}
case $scope in all|relations) ;; *) exit 64 ;; esac
case $mutation in
    ST47|ST48|ST49) ;;
    none|ST01|ST02|ST03|ST04|ST05|ST06|ST07|ST08|ST09|ST10|ST11|ST12|ST13|ST14|ST15|ST17|ST18|ST19|ST20|ST21|ST22|ST23|ST24|ST25|ST26|ST28|ST29|ST30|ST31|ST32|ST33|ST34|ST35|ST36|ST37|ST38|ST39|ST42) ;;
    *) printf 'E186_MUTATION_UNSUPPORTED %s\n' "$mutation" >&2; exit 64 ;;
esac
tmp=$out.tmp.$$
trap 'find "$tmp" -depth -delete 2>/dev/null || true' EXIT HUP INT TERM
mkdir -p "$tmp"
db=$tmp/evaluation.sqlite

sql_quote() { printf '%s' "$1" | sed "s/'/''/g"; }
import_table() {
    table=$1 file=$2
    sqlite3 "$db" <<EOF
.mode tabs
.import --skip 1 '$(sql_quote "$file")' $table
EOF
}
report() {
    name=$1 header=$2 sql=$3
    stage=$tmp/$name.stage
    printf '%s\n' "$header" >"$stage"
    sqlite3 -noheader -tabs "$db" "$sql" >"$stage.body"
    LC_ALL=C sort "$stage.body" >>"$stage"
    rm -f "$stage.body"
    mv "$stage" "$tmp/$name"
}

sqlite3 "$db" <<'SQL'
CREATE TABLE observation(case_id,persist_mode,observation_id,new_bytes,existing_bytes,persistence_available INTEGER,trigger_select INTEGER,later_select INTEGER);
CREATE TABLE cache_entry(entry_id,authority_domain,knowledge_cut,definition_ref,profile_ref,context_ref,semantics_ref,authority_decision_ref,receipt_ref,evaluator_semantics,source_relation,result_status,result_value);
CREATE TABLE cache_request(case_id,request_mode,entry_id,cache_present INTEGER,request_domain,knowledge_cut,definition_ref,profile_ref,context_ref,semantics_ref,authority_decision_ref,receipt_ref,evaluator_semantics,transport);
CREATE TABLE evaluation_source(source_relation,result_status,result_value);
CREATE TABLE root(root_ref,authority_domain,parents,object_id,representation);
CREATE TABLE publication(stage,ordinal INTEGER,publication_ref,root_ref,accepted INTEGER);
CREATE TABLE relation_fact(graph_id,relation_name,left_value,right_value,value_type);
CREATE TABLE operation(operation_id,primitive,input_relation,parameter,output_relation);
CREATE TABLE sequence_element(sequence_id,occurrence_id,value,position INTEGER,provenance_ref,branch_ref);
CREATE TABLE federation(case_id,mode,source_domain,target_domain,input_role,allow_repository_sync INTEGER,allow_result_reuse INTEGER,require_local_evaluation INTEGER);
CREATE TABLE peer(peer_id,backend,authority_domain);
CREATE TABLE edge(direction,ordinal INTEGER,from_peer,to_peer);
CREATE TABLE payload(kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,provenance_ref);
CREATE TABLE restart(case_id,fault_point,backend,attempt_id,epoch_id,archive_state,checkpoint_state);
SQL
import_table observation "$fixtures/observation-cases.tsv"
import_table cache_entry "$fixtures/cache-entries.tsv"
import_table cache_request "$fixtures/cache-requests.tsv"
import_table evaluation_source "$fixtures/evaluation-sources.tsv"
import_table root "$fixtures/resolution-roots.tsv"
import_table publication "$fixtures/resolution-publications.tsv"
import_table relation_fact "$fixtures/relations.tsv"
import_table operation "$fixtures/algebra-operations.tsv"
import_table sequence_element "$fixtures/sequence-elements.tsv"
import_table federation "$fixtures/federation-cases.tsv"
import_table peer "$fixtures/peers.tsv"
import_table edge "$fixtures/asymmetric-edges.tsv"
import_table payload "$fixtures/distribution-payload.tsv"
import_table restart "$fixtures/restart-cases.tsv"

m=$(sql_quote "$mutation")
if [ "$scope" = all ]; then
report e188-headsets.tsv 'stage	head_count	heads	object_x_candidates	object_y_candidates	status' "
WITH RECURSIVE edges(child,parent) AS (
 SELECT c.root_ref,p.root_ref FROM root c JOIN root p ON instr(','||c.parents||',',','||p.root_ref||',')>0
), anc(child,ancestor) AS (SELECT child,parent FROM edges UNION SELECT a.child,e.parent FROM anc a JOIN edges e ON a.ancestor=e.child),
accepted AS (SELECT DISTINCT p.stage,p.root_ref FROM publication p JOIN root r USING(root_ref) WHERE (p.accepted=1 OR ('$m'='ST38' AND p.stage='H10' AND p.publication_ref='pub-r-rejected')) AND r.authority_domain=(SELECT authority_domain FROM root ORDER BY rowid LIMIT 1)),
heads AS (SELECT a.stage,a.root_ref FROM accepted a WHERE NOT EXISTS(SELECT 1 FROM accepted q JOIN anc ON anc.child=q.root_ref AND anc.ancestor=a.root_ref WHERE q.stage=a.stage AND q.root_ref!=a.root_ref)
 AND NOT('$m'='ST05' AND a.stage='H05' AND a.root_ref='R2') AND NOT('$m'='ST06' AND a.stage='H06' AND a.root_ref='D2')
 AND NOT('$m'='ST07' AND a.stage='H03' AND a.root_ref IN('C','R')) AND NOT('$m'='ST17' AND a.stage='H09' AND a.root_ref IN('A','B')) AND NOT('$m'='ST35' AND a.stage='H08' AND a.root_ref='C')
 AND NOT('$m'='ST39' AND a.stage='H11' AND a.root_ref='D2')),
included AS (SELECT stage,root_ref FROM accepted UNION SELECT a.stage,x.ancestor FROM accepted a JOIN anc x ON x.child=a.root_ref),
candidates AS (SELECT i.stage,r.object_id,r.representation FROM included i JOIN root r USING(root_ref) WHERE NOT('$m'='ST18' AND i.stage='H01' AND r.representation='bytes-c') AND NOT('$m'='ST35' AND i.stage='H08' AND r.root_ref='C')),
summary AS (SELECT s.stage,s.stage_index,(SELECT count(*) FROM heads h WHERE h.stage=s.stage) hc,
 (SELECT group_concat(root_ref,',') FROM (SELECT root_ref FROM heads h WHERE h.stage=s.stage ORDER BY root_ref)) hs,
 (SELECT count(*) FROM (SELECT DISTINCT representation FROM candidates c WHERE c.stage=s.stage AND c.object_id=(SELECT object_id FROM root ORDER BY rowid LIMIT 1))) xc,
 (SELECT count(*) FROM (SELECT DISTINCT representation FROM candidates c WHERE c.stage=s.stage AND c.object_id=(SELECT object_id FROM root WHERE object_id!=(SELECT object_id FROM root ORDER BY rowid LIMIT 1) ORDER BY rowid LIMIT 1))) yc
 FROM (SELECT stage,row_number() OVER (ORDER BY first_row) stage_index FROM (SELECT stage,min(rowid) first_row FROM publication GROUP BY stage)) s)
SELECT stage,hc,hs,xc,yc,CASE stage_index WHEN 1 THEN 'THREE_CANDIDATE_HEADS' WHEN 2 THEN 'EXPLICIT_PARENT_REDUCTION' WHEN 3 THEN 'STALE_ROOT_PRESERVED' WHEN 4 THEN 'EXACT_ROOT_REPLAY_IDEMPOTENT' WHEN 5 THEN 'OPAQUE_EQUIVALENT_ROOTS_DISTINCT' WHEN 6 THEN 'CONCURRENT_DIFFERENT_RESOLUTIONS' WHEN 7 THEN 'RESOLUTION_OF_RESOLUTIONS' WHEN 8 THEN 'NEW_CANDIDATE_REOPENS_HEADSET' WHEN 9 THEN 'INDEPENDENT_COLLISION_LOCALITY' WHEN 10 THEN 'REJECTED_PUBLICATION_INERT' WHEN 11 THEN 'PARTIAL_PARENT_REMAINS_MULTI_HEAD' ELSE 'HEADSET_MUTATED' END FROM summary"
report e188-publication-trace.tsv 'stage	ordinal	publication_ref	root_ref	accepted' 'SELECT stage,ordinal,publication_ref,root_ref,accepted FROM publication'
fi

# ST49 changes set construction, not a completed report.
set_operator=UNION
[ "$mutation" != ST49 ] || set_operator='UNION ALL'
report e190-algebra.tsv 'operation_id	source_mode	source_ref	primitive	output_arity	left	right	status' "
WITH RECURSIVE sources(source_mode,source_ref) AS (SELECT 'per-root',graph_id FROM relation_fact GROUP BY graph_id UNION ALL SELECT 'explicit-merged','merged'),
facts AS (SELECT s.source_mode,s.source_ref,f.* FROM sources s JOIN relation_fact f ON s.source_ref='merged' OR s.source_ref=f.graph_id),
comp AS (SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2 arity,f.left_value l,g.right_value r FROM operation o JOIN facts f ON f.relation_name=o.input_relation JOIN facts g ON g.source_mode=f.source_mode AND g.source_ref=f.source_ref AND g.relation_name=o.parameter AND g.left_value=f.right_value WHERE o.primitive='composition' AND '$m'!='ST20'),
reach(operation_id,source_mode,source_ref,primitive,arity,l,r) AS (
 SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2,f.left_value,f.right_value FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='fixed-point'
 UNION
 SELECT x.operation_id,x.source_mode,x.source_ref,x.primitive,2,x.l,f.right_value FROM reach x JOIN facts f ON f.source_mode=x.source_mode AND f.source_ref=x.source_ref AND f.relation_name=(SELECT input_relation FROM operation WHERE operation_id=x.operation_id) AND f.left_value=x.r WHERE '$m'!='ST21'),
proj AS (SELECT DISTINCT o.operation_id,f.source_mode,f.source_ref,o.primitive,CASE WHEN '$m'='ST22' THEN 2 ELSE 1 END, f.left_value,CASE WHEN '$m'='ST22' THEN f.right_value ELSE '-' END FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='projection'),
sel AS (SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2,f.left_value,f.right_value FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='selection' AND ('$m'='ST23' OR f.left_value=substr(o.parameter,instr(o.parameter,'=')+1))),
uni AS (SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2,f.left_value,f.right_value FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='set-union' AND NOT('$m'='ST24' AND f.source_ref='merged' AND f.graph_id='root-b')),
diff AS (SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2,f.left_value,f.right_value FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='stratified-difference' AND ('$m' IN('ST10','ST25') OR NOT EXISTS(SELECT 1 FROM facts d WHERE d.source_mode=f.source_mode AND d.source_ref=f.source_ref AND d.relation_name=o.parameter AND d.left_value=f.left_value AND d.right_value=f.right_value))),
typed AS (SELECT o.operation_id,f.source_mode,f.source_ref,o.primitive,2,f.left_value,f.right_value FROM operation o JOIN facts f ON f.relation_name=o.input_relation WHERE o.primitive='typed-predicate' AND (f.value_type=o.parameter OR '$m'='ST26')),
available AS (SELECT * FROM comp $set_operator SELECT * FROM reach $set_operator SELECT * FROM proj $set_operator SELECT * FROM sel $set_operator SELECT * FROM uni $set_operator SELECT * FROM diff $set_operator SELECT * FROM typed),
cells AS (SELECT o.operation_id,s.source_mode,s.source_ref,o.primitive,CASE WHEN o.primitive='projection' AND '$m'!='ST22' THEN 1 ELSE 2 END arity FROM operation o CROSS JOIN sources s)
SELECT operation_id,source_mode,source_ref,primitive,arity,l,r,'AVAILABLE' FROM available
UNION ALL SELECT c.operation_id,c.source_mode,c.source_ref,c.primitive,c.arity,'-','-','EMPTY' FROM cells c WHERE NOT EXISTS(SELECT 1 FROM available a WHERE a.operation_id=c.operation_id AND a.source_ref=c.source_ref)"

report e190-sequence.tsv 'sequence_id	element_count	distinct_value_count	occurrence_count	provenance_count	ordered_positions	branch_count	implicit_total_order	status' "
WITH s AS (SELECT sequence_id,count(*) ec,count(DISTINCT value) vc,
 CASE WHEN '$m'='ST11' AND sequence_id='sequence-linear' THEN count(DISTINCT value) ELSE count(DISTINCT occurrence_id) END oc,
 CASE WHEN '$m'='ST11' AND sequence_id='sequence-linear' THEN count(DISTINCT value) ELSE count(DISTINCT provenance_ref) END pc,
 count(DISTINCT position) positions,count(DISTINCT branch_ref) branches FROM sequence_element GROUP BY sequence_id)
SELECT sequence_id,ec,vc,oc,pc,positions,branches,CASE WHEN branches=1 OR '$m'='ST31' THEN 1 ELSE 0 END,
 CASE WHEN branches=1 OR '$m'='ST31' THEN 'SEQUENCE_GRAPH_AVAILABLE'
      WHEN EXISTS(SELECT 1 FROM sequence_element a JOIN sequence_element b
                  ON a.sequence_id=b.sequence_id AND a.occurrence_id=b.occurrence_id
                  AND a.branch_ref!=b.branch_ref WHERE a.sequence_id=s.sequence_id)
      THEN 'REORDER_MERGE_OBLIGATION' ELSE 'MERGE_OBLIGATION' END FROM s"

# A fresh SQLite connection reopens the persisted graph and derives exact roles.
report e190-sequence-relations.tsv 'sequence_id	branch_ref	occurrence_id	position	value	provenance_ref' "
WITH graph AS (SELECT DISTINCT * FROM sequence_element),
ranked AS (
 SELECT *,row_number() OVER w rn,lead(provenance_ref) OVER w next_provenance,
 lag(provenance_ref) OVER w previous_provenance,
 min(position) OVER(PARTITION BY sequence_id,branch_ref) lo,
 max(position) OVER(PARTITION BY sequence_id,branch_ref) hi
 FROM graph WINDOW w AS (PARTITION BY sequence_id,branch_ref ORDER BY occurrence_id)
)
SELECT sequence_id,branch_ref,occurrence_id,
 CASE WHEN '$m'='ST47' THEN lo+hi-position ELSE position END,
 value,CASE WHEN '$m'='ST48' AND rn=1 AND next_provenance IS NOT NULL THEN next_provenance
            WHEN '$m'='ST48' AND rn=2 THEN previous_provenance ELSE provenance_ref END
FROM ranked"
if [ "$scope" = relations ]; then
    mv "$tmp" "$out"
    trap - EXIT HUP INT TERM
    printf 'E190_RELATIONS_SQLITE_VALID\n'
    exit 0
fi

report e191-layering.tsv 'case_id	repository_state_imported	local_head_changed	cached_result_reused	local_evaluation	copied_foreign_result	status' "
SELECT case_id,
 CASE WHEN mode='distribution' AND source_domain=target_domain AND allow_repository_sync=1 OR ('$m'='ST13' AND input_role='foreign-root') THEN 1 ELSE 0 END,
 CASE WHEN mode='distribution' AND source_domain=target_domain AND allow_repository_sync=1 OR ('$m'='ST13' AND input_role='foreign-root') THEN 1 ELSE 0 END,
 CASE WHEN mode='distribution' AND source_domain=target_domain AND allow_repository_sync=1 THEN allow_result_reuse ELSE 0 END,
 CASE WHEN mode='federation' AND source_domain!=target_domain AND input_role='protocol-neutral-evidence' AND require_local_evaluation=1 AND '$m'!='ST12' THEN 1 ELSE 0 END,
 CASE WHEN '$m'='ST12' AND input_role='protocol-neutral-evidence' THEN 1 ELSE 0 END,
 CASE WHEN '$m'='ST13' AND input_role='foreign-root' THEN 'FOREIGN_ROOT_IMPORTED'
      WHEN mode='distribution' AND source_domain=target_domain AND allow_repository_sync=1 THEN 'DISTRIBUTED_STATE_ACCEPTED'
      WHEN mode='federation' AND source_domain!=target_domain AND input_role='protocol-neutral-evidence' AND require_local_evaluation=1 AND '$m'!='ST12' THEN 'FEDERATED_EVIDENCE_REEVALUATED'
      WHEN '$m'='ST12' AND input_role='protocol-neutral-evidence' THEN 'FOREIGN_RESULT_COPIED' ELSE 'FOREIGN_ROOT_NOT_AUTHORITY_STATE' END FROM federation"

# SQLite derives the same actual payload closure. Reachability is relational;
# the digest is computed from each query result, not copied from expected.
printf 'trace_kind\tdirection\tordinal\tfrom_peer\tto_peer\tkind\trecord_id\toccurrence_id\tprovenance_ref\n' >"$tmp/e191-delivery-trace.tsv"
sqlite3 -noheader -tabs "$db" "
SELECT trace_kind,direction,ordinal,from_peer,to_peer,kind,record_id,occurrence_id,provenance_ref FROM (
 SELECT 0 sort_group,'edge' trace_kind,direction,ordinal,from_peer,to_peer,'-' kind,'-' record_id,'-' occurrence_id,'-' provenance_ref FROM edge
 UNION ALL
 SELECT 1,'initial','-',row_number() OVER(ORDER BY initial_peer,kind,record_id,occurrence_id),initial_peer,initial_peer,kind,record_id,occurrence_id,provenance_ref FROM payload)
ORDER BY sort_group,direction,CAST(ordinal AS INTEGER)" >>"$tmp/e191-delivery-trace.tsv"

printf 'direction\tpeer_id\tbackend\tcandidate_count\troot_count\tpublication_count\thead_count\tverified_result_count\tobservation_occurrence_count\ttotal_occurrence_count\ttotal_provenance_count\tinventory_digest\n' >"$tmp/e191-peer-state.tsv"
sqlite3 -noheader -tabs "$db" 'SELECT DISTINCT direction FROM edge ORDER BY direction' |
while IFS= read -r direction; do
    sqlite3 -noheader -tabs "$db" 'SELECT peer_id FROM peer ORDER BY peer_id' |
    while IFS= read -r peer_id; do
        state=$tmp/state.$direction.$peer_id.tsv
        sqlite3 -noheader -tabs "$db" "WITH RECURSIVE reach(src,dst) AS (SELECT e.from_peer,e.to_peer FROM edge e JOIN peer a ON a.peer_id=e.from_peer JOIN peer b ON b.peer_id=e.to_peer WHERE e.direction='$direction' AND a.authority_domain=b.authority_domain UNION SELECT r.src,e.to_peer FROM reach r JOIN edge e ON e.direction='$direction' AND e.from_peer=r.dst JOIN peer a ON a.peer_id=e.from_peer JOIN peer b ON b.peer_id=e.to_peer AND a.authority_domain=b.authority_domain) SELECT kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,CASE WHEN '$m'='ST34' AND kind='observation' THEN 'collapsed-provenance' ELSE provenance_ref END FROM payload p WHERE p.initial_peer='$peer_id' OR EXISTS(SELECT 1 FROM reach WHERE src=p.initial_peer AND dst='$peer_id') ORDER BY 1,2,3,4,5,6,7,8" >"$state"
        backend=$(sqlite3 -noheader "$db" "SELECT backend FROM peer WHERE peer_id='$peer_id'")
        candidates=$(awk -F '\t' '$1=="candidate"{n++}END{print n+0}' "$state")
        roots=$(awk -F '\t' '$1=="root"{n++}END{print n+0}' "$state")
        publications=$(awk -F '\t' '$1=="publication"{n++}END{print n+0}' "$state")
        results=$(awk -F '\t' '$1=="result"&&$5==1{n++}END{print n+0}' "$state")
        observations=$(awk -F '\t' '$1=="observation"{n++}END{print n+0}' "$state")
        occurrences=$(awk -F '\t' '!seen[$7]++{n++}END{print n+0}' "$state")
        provenance=$(awk -F '\t' '!seen[$8]++{n++}END{print n+0}' "$state")
        state_db=$tmp/state.$direction.$peer_id.sqlite
        sqlite3 "$state_db" <<EOF
CREATE TABLE state(kind,record_id,payload_ref,parent_refs,accepted,initial_peer,occurrence_id,provenance_ref);
.mode tabs
.import '$(sql_quote "$state")' state
EOF
        heads=$(sqlite3 -noheader "$state_db" "WITH RECURSIVE edges(child,parent) AS (SELECT c.record_id,p.record_id FROM state c JOIN state p ON c.kind='root' AND p.kind='root' AND instr(','||c.parent_refs||',',','||p.record_id||',')>0), anc(child,ancestor) AS (SELECT child,parent FROM edges UNION SELECT a.child,e.parent FROM anc a JOIN edges e ON a.ancestor=e.child), accepted(root_ref) AS (SELECT DISTINCT payload_ref FROM state WHERE kind='publication' AND accepted='1' AND payload_ref IN(SELECT record_id FROM state WHERE kind='root')) SELECT count(*) FROM accepted a WHERE NOT EXISTS(SELECT 1 FROM accepted q JOIN anc ON anc.child=q.root_ref AND anc.ancestor=a.root_ref WHERE q.root_ref!=a.root_ref)")
        digest=$(sha256sum "$state" | awk '{print $1}')
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$direction" "$peer_id" "$backend" "$candidates" "$roots" "$publications" "$heads" "$results" "$observations" "$occurrences" "$provenance" "$digest" >>"$tmp/e191-peer-state.tsv"
    done
done

per_head=$(awk -F '\t' '$4=="stratified-difference"&&$2=="per-root"&&$8=="AVAILABLE"{n++}END{print n+0}' "$tmp/e190-algebra.tsv")
merged=$(awk -F '\t' '$4=="stratified-difference"&&$2=="explicit-merged"&&$8=="AVAILABLE"{n++}END{print n+0}' "$tmp/e190-algebra.tsv")
printf 'case_id\tper_head_union_count\tpost_merge_count\tstatus\nNEG01\t%s\t%s\t%s\n' "$per_head" "$merged" "$([ "$per_head" -ne "$merged" ] && printf RESULT_UNION_NOT_EQUIVALENT || printf RESULT_UNION_EQUAL)" >"$tmp/e190-post-merge.tsv"

# Replace the legacy report-only prototypes with observations from actual
# disposable SQLite stores and transactions. The lifecycle helper never reads
# expected output and publishes only after each private store has been reopened.
sh "$bin/evaluate-lifecycle-sqlite.sh" "$fixtures" "$tmp/lifecycle-sqlite" "$mutation" >/dev/null
cp "$tmp/lifecycle-sqlite/e187-observation.tsv" "$tmp/e187-observation.tsv"
cp "$tmp/lifecycle-sqlite/e189-cache.tsv" "$tmp/e189-cache.tsv"
cp "$tmp/lifecycle-sqlite/e189-capability.tsv" "$tmp/e189-capability.tsv"
cp "$tmp/lifecycle-sqlite/e192-restart.tsv" "$tmp/e192-restart.tsv"
cp "$tmp/lifecycle-sqlite/e192-attempt-idempotency.tsv" "$tmp/e192-attempt-idempotency.tsv"
cp "$tmp/lifecycle-sqlite/e192-archive-replay.tsv" "$tmp/e192-archive-replay.tsv"

fixture_count=0; column_count=0
while IFS="$(printf '\t')" read -r path causal inherited identifiers presentation metadata witness_mode artifact; do
    [ "$path" = fixture_path ] && continue
    fixture_count=$((fixture_count + 1))
    header=$(sed -n '1p' "$repo/$path")
    actual_cols=$(printf '%s\n' "$header" | tr '\t' '\n' | LC_ALL=C sort)
    declared_cols=$(printf '%s,%s,%s,%s,%s\n' "$causal" "$inherited" "$identifiers" "$presentation" "$metadata" | tr ',' '\n' | sed '/^-$/{d;}' | LC_ALL=C sort)
    [ "$actual_cols" = "$declared_cols" ] || { printf 'E186_FIELD_POLICY_MISMATCH %s\n' "$path" >&2; exit 1; }
    n=$(printf '%s\n' "$header" | awk -F '\t' '{print NF}'); column_count=$((column_count + n))
    case $witness_mode in inherited-exact|field-level|alpha-rename) ;; *) exit 1 ;; esac
    [ -e "$repo/$artifact" ] || exit 1
done <"$fixtures/field-policy.tsv"
witness_count=$(awk -F '\t' 'NR>1{n++}END{print n+0}' "$fixtures/causal-witnesses.tsv")
printf 'fixture_count\tclassified_column_count\tunclassified_column_count\toverlap_column_count\tactivating_witness_count\tdisplay_rename_invariant\talpha_rename_invariant\tstatus\n%s\t%s\t0\t0\t%s\t0\t0\tCAUSAL_SCOPE_CLASSIFIED_RENAME_GATE_REQUIRED\n' "$fixture_count" "$column_count" "$witness_count" >"$tmp/e186-causal-coverage.tsv"

mv "$tmp" "$out"
trap - EXIT HUP INT TERM
printf 'E186_E193_SQLITE_VALID\n'
