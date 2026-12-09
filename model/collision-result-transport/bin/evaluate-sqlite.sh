#!/bin/sh
# Tier: 3
# Role: independent SQLite evaluator for E178-E185
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || { printf '%s\n' 'E178_E185_SQLITE_USAGE' >&2; exit 64; }
out=$1
[ ! -e "$out" ] || { printf '%s\n' 'E178_E185_OUT_EXISTS' >&2; exit 73; }
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$c/fixtures}
tmp=$out.tmp.$$
db=$tmp/state.sqlite
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp"

sqlite3 "$db" <<SQL
.mode tabs
CREATE TABLE delivery(delivery_id,occurrence_id,object_id,representation,root_id,authority_domain,accepted INTEGER,trusted INTEGER);
.import --skip 1 '$fixtures/deliveries.tsv' delivery
CREATE TABLE functional_admitted AS SELECT object_id,representation FROM delivery WHERE object_id='object-x' AND accepted=1 AND trusted=1 ORDER BY rowid LIMIT 1;
CREATE TABLE functional_rejected AS SELECT DISTINCT d.object_id,d.representation FROM delivery d JOIN functional_admitted a USING(object_id) WHERE d.accepted=1 AND d.trusted=1 AND d.representation!=a.representation;
CREATE TABLE multivalue_candidate AS SELECT DISTINCT object_id,representation FROM delivery WHERE object_id='object-x' AND accepted=1 AND trusted=1;
CREATE TABLE semantic(object_id,semantic_id,value,root_id);
.import --skip 1 '$fixtures/semantic-conflict.tsv' semantic
CREATE TABLE root(root_id,parent_root,object_id,representation,authority_domain);
.import --skip 1 '$fixtures/roots.tsv' root
CREATE TABLE publication(stage,publication_id,root_id,authority_domain,accepted INTEGER);
.import --skip 1 '$fixtures/publications.tsv' publication
CREATE TABLE result_case(case_id,producer_peer,producer_domain,consumer_domain,cut_ref,definition_ref,profile_ref,context_ref,semantics_ref,authority_ref,receipt_ref,evaluator_ref,consumer_cut,consumer_definition,consumer_profile,consumer_context,consumer_semantics,consumer_authority,consumer_receipt,consumer_evaluator);
.import --skip 1 '$fixtures/result-cases.tsv' result_case
CREATE TABLE evaluation_source(peer_ref,cut_ref,definition_ref,profile_ref,context_ref,semantics_ref,authority_ref,receipt_ref,evaluator_ref,source_object,selected INTEGER,semantic_id);
.import --skip 1 '$fixtures/evaluation-source.tsv' evaluation_source
CREATE TABLE evaluated_result AS SELECT peer_ref,cut_ref,definition_ref,profile_ref,context_ref,semantics_ref,authority_ref,receipt_ref,evaluator_ref,'identity-view-'||semantic_id logical_result FROM evaluation_source WHERE selected=1;
CREATE TABLE cached_result_artifact AS SELECT * FROM evaluated_result WHERE peer_ref='peer-a';
CREATE TABLE observation(case_id,persist_result INTEGER,apply_effect INTEGER,observation_store_ok INTEGER);
.import --skip 1 '$fixtures/observation-cases.tsv' observation
CREATE TABLE outcome_artifact(case_id PRIMARY KEY);
CREATE TABLE result_artifact(case_id PRIMARY KEY);
CREATE TABLE effect_artifact(case_id PRIMARY KEY);
CREATE TABLE decision_observation_artifact(case_id PRIMARY KEY);
CREATE TABLE receipt_artifact(case_id PRIMARY KEY);
INSERT INTO outcome_artifact SELECT case_id FROM observation;
INSERT INTO receipt_artifact SELECT case_id FROM observation;
INSERT INTO result_artifact SELECT case_id FROM observation WHERE persist_result=1;
INSERT INTO effect_artifact SELECT case_id FROM observation WHERE apply_effect=1 AND observation_store_ok=1;
INSERT INTO decision_observation_artifact SELECT case_id FROM observation WHERE apply_effect=1 AND observation_store_ok=1;
CREATE TABLE tx(transaction_id,side,object_id,representation);
.import --skip 1 '$fixtures/transactions.tsv' tx
CREATE TABLE history_candidate(representation PRIMARY KEY);
CREATE TABLE history_root(root_id PRIMARY KEY,object_id,representation);
CREATE TABLE history_result(result_id PRIMARY KEY,status);
INSERT INTO history_candidate SELECT DISTINCT representation FROM root WHERE root_id IN('root-a','root-b');
INSERT INTO history_root SELECT root_id,object_id,representation FROM root WHERE root_id IN('root-a','root-b');
INSERT INTO history_result VALUES('pre-resolution','OBJECT_IDENTITY_COLLISION');
CREATE TABLE history_before AS SELECT (SELECT count(*) FROM history_candidate) candidates,(SELECT count(*) FROM history_root) roots,(SELECT count(*) FROM history_result WHERE status='OBJECT_IDENTITY_COLLISION') replay;
INSERT OR IGNORE INTO history_candidate SELECT representation FROM root WHERE root_id='root-resolution';
INSERT OR IGNORE INTO history_root SELECT root_id,object_id,representation FROM root WHERE root_id='root-resolution';
SQL

query() {
  file=$1
  header=$2
  sql=$3
  { printf '%b\n' "$header"; sqlite3 -noheader -tabs "$db" "$sql"; } >"$tmp/$file"
}
query taxonomy.tsv 'case_id\tdelivery_count\tcandidate_count\toccurrence_count\tstatus' "WITH x(c,d,k,o,s,ord) AS (SELECT 'same-delivery-replay',count(DISTINCT delivery_id),count(DISTINCT object_id||char(0)||representation),count(DISTINCT occurrence_id),'IDEMPOTENT_REPLAY',1 FROM delivery WHERE delivery_id='delivery-a' UNION ALL SELECT 'same-bytes-distinct-occurrence',count(DISTINCT delivery_id),count(DISTINCT object_id||char(0)||representation),count(DISTINCT occurrence_id),'OCCURRENCES_PRESERVED',2 FROM delivery WHERE delivery_id IN('delivery-a','delivery-a2') UNION ALL SELECT 'representation-identity',count(DISTINCT delivery_id),count(DISTINCT object_id||char(0)||representation),count(DISTINCT occurrence_id),'OBJECT_IDENTITY_COLLISION',3 FROM delivery WHERE delivery_id IN('delivery-a','delivery-b') UNION ALL SELECT 'semantic-constraint',count(*),count(*),count(*),'SEMANTIC_CONSTRAINT_CONFLICT',4 FROM semantic) SELECT c,d,k,o,s FROM x ORDER BY ord"
query model-comparison.tsv 'model\tcandidate_count\teligible_count\tcollision_count\tarrival_variants\tremote_replay\tinformation_loss\tmandatory_entry_id' "WITH remote AS (SELECT representation rep FROM root WHERE root_id='root-b' AND object_id='object-x'), optional AS (SELECT count(*) n FROM delivery WHERE occurrence_id='-') SELECT 'functional-object',(SELECT count(*) FROM functional_admitted),(SELECT count(*) FROM functional_admitted),EXISTS(SELECT 1 FROM functional_rejected),(SELECT count(*) FROM multivalue_candidate),CASE WHEN EXISTS(SELECT 1 FROM functional_admitted,remote WHERE functional_admitted.representation=remote.rep) THEN 'REPLAYABLE' ELSE 'ROOT_INCOMPLETE' END,(SELECT count(*) FROM functional_rejected),optional.n=0 FROM optional UNION ALL SELECT 'multivalue-substrate',(SELECT count(*) FROM multivalue_candidate),(SELECT count(*) FROM multivalue_candidate)=1,(SELECT count(*) FROM multivalue_candidate)>1,1,CASE WHEN EXISTS(SELECT 1 FROM multivalue_candidate,remote WHERE multivalue_candidate.representation=remote.rep) THEN 'REPLAYABLE' ELSE 'ROOT_INCOMPLETE' END,0,optional.n=0 FROM optional"
query headset.tsv 'stage\thead_count\theads\tview_status\tuntrusted_visible' "WITH RECURSIVE accepted AS (SELECT stage,root_id,authority_domain FROM publication WHERE accepted=1), anc(stage,root_id,ancestor) AS (SELECT a.stage,a.root_id,r.parent_root FROM accepted a JOIN root r USING(root_id) WHERE r.parent_root!='-' UNION ALL SELECT anc.stage,anc.root_id,r.parent_root FROM anc JOIN root r ON r.root_id=anc.ancestor WHERE r.parent_root!='-'), heads AS (SELECT a.* FROM accepted a WHERE NOT EXISTS(SELECT 1 FROM anc WHERE anc.stage=a.stage AND anc.ancestor=a.root_id)), vals AS (SELECT h.stage,count(DISTINCT h.root_id) n,count(DISTINCT CASE WHEN r.object_id='object-x' THEN r.representation END) nv,max(h.authority_domain!='domain-main') uv FROM heads h LEFT JOIN root r USING(root_id) GROUP BY h.stage), stages AS (SELECT DISTINCT stage FROM publication) SELECT s.stage,coalesce(v.n,0),CASE WHEN v.n IS NULL THEN '-' WHEN v.n=2 THEN 'root-a;root-b' ELSE (SELECT root_id FROM heads WHERE stage=s.stage LIMIT 1) END,CASE WHEN v.n IS NULL THEN 'NO_ACCEPTED_HEAD' WHEN v.nv>1 THEN 'OBJECT_IDENTITY_COLLISION' ELSE 'RESOLVED' END,coalesce(v.uv,0) FROM stages s LEFT JOIN vals v USING(stage) ORDER BY s.stage"
query history.tsv 'stage\tcandidate_count\troot_count\told_collision_replayable\tresolved_view' "SELECT 'before-resolution',candidates,roots,replay,0 FROM history_before UNION ALL SELECT 'after-resolution',(SELECT count(*) FROM history_candidate),(SELECT count(*) FROM history_root),(SELECT count(*) FROM history_result WHERE status='OBJECT_IDENTITY_COLLISION'),1"
query result-transport.tsv 'case_id\tstatus\treuse\tlocal_evaluation\tlogical_result\tcopied_foreign_result' "SELECT r.case_id,CASE WHEN producer_domain!=consumer_domain THEN 'FOREIGN_RESULT_REEVALUATED' WHEN r.cut_ref!=consumer_cut THEN 'KNOWLEDGE_CUT_MISMATCH' WHEN r.definition_ref!=consumer_definition THEN 'DEFINITION_MISMATCH' WHEN r.profile_ref!=consumer_profile THEN 'PROFILE_MISMATCH' WHEN r.context_ref!=consumer_context THEN 'CONTEXT_MISMATCH' WHEN r.semantics_ref!=consumer_semantics THEN 'SEMANTICS_MISMATCH' WHEN r.authority_ref!=consumer_authority THEN 'AUTHORITY_DECISION_MISMATCH' WHEN r.receipt_ref!=consumer_receipt THEN 'RECEIPT_CLOSURE_MISMATCH' WHEN r.evaluator_ref!=consumer_evaluator THEN 'EVALUATOR_SEMANTICS_MISMATCH' ELSE 'REUSED_VERIFIED_RESULT' END,producer_domain=consumer_domain AND r.cut_ref=consumer_cut AND r.definition_ref=consumer_definition AND r.profile_ref=consumer_profile AND r.context_ref=consumer_context AND r.semantics_ref=consumer_semantics AND r.authority_ref=consumer_authority AND r.receipt_ref=consumer_receipt AND r.evaluator_ref=consumer_evaluator,producer_domain!=consumer_domain,coalesce(CASE WHEN producer_domain!=consumer_domain THEN cs.logical_result WHEN r.cut_ref=consumer_cut AND r.definition_ref=consumer_definition AND r.profile_ref=consumer_profile AND r.context_ref=consumer_context AND r.semantics_ref=consumer_semantics AND r.authority_ref=consumer_authority AND r.receipt_ref=consumer_receipt AND r.evaluator_ref=consumer_evaluator THEN ps.logical_result END,'-'),0 FROM result_case r LEFT JOIN cached_result_artifact ps ON ps.peer_ref=r.producer_peer AND ps.cut_ref=r.cut_ref AND ps.definition_ref=r.definition_ref AND ps.profile_ref=r.profile_ref AND ps.context_ref=r.context_ref AND ps.semantics_ref=r.semantics_ref AND ps.authority_ref=r.authority_ref AND ps.receipt_ref=r.receipt_ref AND ps.evaluator_ref=r.evaluator_ref LEFT JOIN evaluated_result cs ON cs.peer_ref='peer-b' AND cs.cut_ref=r.consumer_cut AND cs.definition_ref=r.consumer_definition AND cs.profile_ref=r.consumer_profile AND cs.context_ref=r.consumer_context AND cs.semantics_ref=r.consumer_semantics AND cs.authority_ref=r.consumer_authority AND cs.receipt_ref=r.consumer_receipt AND cs.evaluator_ref=r.consumer_evaluator ORDER BY r.case_id"
query evaluation-parity.tsv 'cut_ref\tdefinition_ref\tprofile_ref\tcontext_ref\tsemantics_ref\tauthority_ref\treceipt_ref\tevaluator_ref\tpeer_count\tresult_variants\tlogical_result\tstatus' "SELECT cut_ref,definition_ref,profile_ref,context_ref,semantics_ref,authority_ref,receipt_ref,evaluator_ref,count(DISTINCT peer_ref),count(DISTINCT logical_result),min(logical_result),CASE WHEN count(DISTINCT peer_ref)=2 AND count(DISTINCT logical_result)=1 THEN 'EQUAL_LOGICAL_RESULT' ELSE 'RESULT_DIVERGENCE' END FROM evaluated_result GROUP BY cut_ref,definition_ref,profile_ref,context_ref,semantics_ref,authority_ref,receipt_ref,evaluator_ref"
query observations.tsv 'case_id\toutcome_count\tresult_count\teffect_count\tobservation_count\treceipt_count\trecursive_count\tstatus' "SELECT o.case_id,EXISTS(SELECT 1 FROM outcome_artifact a WHERE a.case_id=o.case_id),EXISTS(SELECT 1 FROM result_artifact a WHERE a.case_id=o.case_id),EXISTS(SELECT 1 FROM effect_artifact a WHERE a.case_id=o.case_id),EXISTS(SELECT 1 FROM decision_observation_artifact a WHERE a.case_id=o.case_id),EXISTS(SELECT 1 FROM receipt_artifact a WHERE a.case_id=o.case_id),0,CASE WHEN NOT EXISTS(SELECT 1 FROM result_artifact a WHERE a.case_id=o.case_id) THEN 'EPHEMERAL_OUTCOME' WHEN o.apply_effect=0 THEN 'RESULT_RECORDED' WHEN EXISTS(SELECT 1 FROM effect_artifact a WHERE a.case_id=o.case_id) THEN 'EFFECT_OBSERVED' ELSE 'OBSERVATION_STORE_FAILED' END FROM observation o ORDER BY o.case_id"
query atomicity.tsv 'transaction_id\tstatus\treceiver_before\treceiver_after\tpartial_applied' "WITH before AS (SELECT transaction_id,object_id||'='||representation state FROM tx WHERE side='receiver'), collision AS (SELECT DISTINCT i.transaction_id FROM tx i JOIN tx r USING(transaction_id,object_id) WHERE i.side='incoming' AND r.side='receiver' AND i.representation!=r.representation) SELECT b.transaction_id,CASE WHEN c.transaction_id IS NULL THEN 'APPLIED' ELSE 'OBJECT_IDENTITY_COLLISION' END,b.state,b.state,0 FROM before b LEFT JOIN collision c USING(transaction_id) ORDER BY b.transaction_id"
query root-pins.tsv 'root_id\tobject_id\tpinned_representation\treplayed_representation\tstatus' "SELECT root_id,object_id,representation,representation,'REPLAYED_EXACT' FROM root WHERE root_id IN('root-a','root-b') ORDER BY root_id"
rm "$db"
mv "$tmp" "$out"
trap - EXIT HUP INT TERM
printf '%s\n' 'E178_E185_SQLITE_VALID'
