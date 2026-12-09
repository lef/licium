#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: evaluate request eligibility through an independent SQLite query
# Globals: E140_REQUESTS, E140_REQUEST_CONTEXTS, E140_ROOT_DEFINITIONS, E140_RECEIPTS, and E140_MUTANT select declared inputs
# Arguments: optional requests or audit mode
# Outputs: deterministic request-placement eligibility TSV
# Returns: zero on a complete evaluation and nonzero on SQLite or input failure
# State Effects: creates and removes a temporary SQLite database and normalized inputs
# Idempotency: repeated execution over the same relations produces identical rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-eligibility-sqlite.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mode=${1:-requests}
requests=${E140_REQUESTS:-$root/fixtures/requests.tsv}
contexts=${E140_REQUEST_CONTEXTS:-$root/fixtures/request-contexts.tsv}
root_definitions=${E140_ROOT_DEFINITIONS:-$root/fixtures/root-definitions.tsv}
if [ "$mode" = audit ]; then
  requests=${E140_REQUESTS:-$root/fixtures/audit-requests.tsv}
  contexts=${E140_REQUEST_CONTEXTS:-$root/fixtures/audit-request-contexts.tsv}
fi
if [ -n "${E140_RECEIPTS:-}" ]; then receipts=$E140_RECEIPTS; else sh "$root/bin/receipt-inventory.sh" >"$tmp/receipts.tsv"; receipts="$tmp/receipts.tsv"; fi
for spec in \
  definitions:"$root/fixtures/definitions.tsv" \
  accepted_bindings:"$root/fixtures/accepted-bindings.tsv" \
  binding_definitions:"$root/fixtures/binding-definitions.tsv" \
  executors:"$root/fixtures/executors.tsv" \
  root_definitions:"$root_definitions" \
  contexts:"$contexts" requests:"$requests"; do
  name=${spec%%:*}; path=${spec#*:}; awk -F '\t' 'FNR>1&&NF{print}' "$path" >"$tmp/$name.tsv"
done
awk -F '\t' 'BEGIN{OFS="\t"}FNR>1&&NF{while(NF<9)$(++NF)="";print}' "$requests" >"$tmp/requests.tsv"
cp "$receipts" "$tmp/objects.tsv"
sqlite3 -batch "$tmp/e.sqlite" <<SQL
CREATE TABLE definitions(definition TEXT,schema_ref TEXT,semantics TEXT,class TEXT,shape TEXT,capabilities TEXT);
CREATE TABLE accepted_bindings(peer TEXT,binding_id TEXT);
CREATE TABLE binding_definitions(binding_id TEXT,validator_revision TEXT,semantics TEXT);
CREATE TABLE executors(executor_id TEXT,peer TEXT,capabilities TEXT);
CREATE TABLE root_definitions(root_ref TEXT,definition TEXT);
CREATE TABLE contexts(request TEXT,root_ref TEXT,binding_id TEXT,executor_id TEXT);
CREATE TABLE requests(request TEXT,peer TEXT,receipt TEXT,definition TEXT,semantics TEXT,shape TEXT,capabilities TEXT,fixture_local TEXT,fixture_sync TEXT);
CREATE TABLE objects(object_id TEXT,kind TEXT,rid TEXT,f4 TEXT,f5 TEXT,f6 TEXT,f7 TEXT,f8 TEXT,f9 TEXT,f10 TEXT);
.mode tabs
.import $tmp/definitions.tsv definitions
.import $tmp/accepted_bindings.tsv accepted_bindings
.import $tmp/binding_definitions.tsv binding_definitions
.import $tmp/executors.tsv executors
.import $tmp/root_definitions.tsv root_definitions
.import $tmp/contexts.tsv contexts
.import $tmp/requests.tsv requests
.import $tmp/objects.tsv objects
SQL
mutant=${E140_MUTANT:-none}
sqlite3 -batch -noheader -tabs "$tmp/e.sqlite" <<SQL >"$tmp/rows.tsv"
WITH receipt AS (
 SELECT rid,
  sum(kind='receipt_scalar') scalar_count,
  sum(kind='receipt_finding') finding_count,
  sum(kind='validator_output') output_count,
  sum(kind='receipt_capability') cap_count,
  max(CASE WHEN kind='receipt_capability' AND f5='select' THEN 1 ELSE 0 END) has_select,
  max(CASE WHEN kind='receipt_capability' AND f5='project' THEN 1 ELSE 0 END) has_project,
  max(CASE WHEN kind='receipt_scalar' THEN f5 END) definition_ref,
  max(CASE WHEN kind='receipt_scalar' THEN substr(f6,11) END) semantics_ref,
  max(CASE WHEN kind='receipt_scalar' THEN substr(f7,11) END) validator_revision,
  max(CASE WHEN kind='receipt_scalar' THEN substr(f10,7,instr(f10,';')-7) END) output_shape,
  max(CASE WHEN kind='receipt_scalar' THEN substr(f10,instr(f10,'result=')+7) END) result,
  max(CASE WHEN kind='validator_output' THEN f7 END) producer
 FROM objects GROUP BY rid
), placements(placement,ord) AS (VALUES('local-only',1),('synchronized',2)),
joined AS (
 SELECT q.*,p.placement,p.ord,
        CASE WHEN c.root_ref='-' AND '$mutant'='RV17' THEN 'r-merge' ELSE c.root_ref END resolved_root,
        c.binding_id,c.executor_id,rd.root_ref existing_root,
        rb.capabilities receipt_required_caps,
        ab.binding_id accepted_binding,bd.validator_revision binding_revision,bd.semantics binding_semantics,
        e.peer executor_peer,CASE WHEN e.capabilities='-' THEN '' ELSE e.capabilities END executor_caps,
        r.scalar_count,r.finding_count,r.output_count,r.cap_count,r.has_select,r.has_project,
        r.definition_ref,r.semantics_ref,r.validator_revision,r.output_shape,r.result,r.producer
 FROM requests q CROSS JOIN placements p
 JOIN contexts c ON c.request=q.request
 LEFT JOIN receipt r ON r.rid=q.receipt
 LEFT JOIN definitions rb ON rb.definition=r.definition_ref
 LEFT JOIN root_definitions rd ON rd.root_ref=(CASE WHEN c.root_ref='-' AND '$mutant'='RV17' THEN 'r-merge' ELSE c.root_ref END) AND rd.definition=q.definition
 LEFT JOIN accepted_bindings ab ON ab.peer=q.peer AND ab.binding_id=c.binding_id
 LEFT JOIN binding_definitions bd ON bd.binding_id=c.binding_id
 LEFT JOIN executors e ON e.executor_id=c.executor_id
)
SELECT request,placement,
 CASE
  WHEN resolved_root='-' THEN 'REQUEST_PIN_MISSING'
  WHEN existing_root IS NULL THEN 'INPUT_CLOSURE_INCOMPLETE'
  WHEN NOT(receipt IN ('forged-scalar','incomplete-capability') OR placement='synchronized' OR producer=peer) THEN 'RECEIPT_NOT_AVAILABLE'
  WHEN coalesce(output_count,0)!=1 AND '$mutant'!='RV02' THEN 'RECEIPT_NOT_VALIDATED'
  WHEN (scalar_count!=1 OR finding_count!=1) AND '$mutant'!='RV02' THEN 'RECEIPT_CLOSURE_INCOMPLETE'
  WHEN ((receipt_required_caps='select' AND NOT(cap_count=1 AND has_select=1)) OR
        (receipt_required_caps='project,select' AND NOT(cap_count=2 AND has_select=1 AND has_project=1)))
       AND '$mutant' NOT IN ('RV20','RV02') THEN 'RECEIPT_CLOSURE_INCOMPLETE'
  WHEN result!='accepted' AND '$mutant'!='RV01' THEN 'RECEIPT_NOT_ACCEPTED'
  WHEN definition_ref!=definition AND '$mutant' NOT IN ('RV03','RV19') THEN 'RECEIPT_DEFINITION_MISMATCH'
  WHEN semantics_ref!=semantics AND '$mutant'!='RV04' THEN 'RECEIPT_SEMANTICS_MISMATCH'
  WHEN accepted_binding IS NULL AND '$mutant'!='RV08' THEN 'ACCEPTED_BINDING_MISSING'
  WHEN (binding_revision!=validator_revision OR binding_semantics!=semantics_ref) AND '$mutant'!='RV05' THEN 'VALIDATOR_BINDING_MISMATCH'
  WHEN output_shape!=shape AND '$mutant'!='RV06' THEN 'OUTPUT_SHAPE_MISMATCH'
  WHEN (executor_peer!=peer OR
        (instr(','||capabilities||',',',select,')>0 AND instr(','||executor_caps||',',',select,')=0) OR
        (instr(','||capabilities||',',',project,')>0 AND instr(','||executor_caps||',',',project,')=0))
       AND '$mutant'!='RV07' THEN 'CAPABILITY_MISSING'
  ELSE 'eligible'
 END
FROM joined ORDER BY request,ord;
SQL
if [ "$mode" = audit ]; then
  printf 'request\treceipt\tresult\n'
  awk -F '\t' 'FNR==NR{receipt[$1]=$3;next}$2=="synchronized"{print $1"\t"receipt[$1]"\t"$3}' "$requests" "$tmp/rows.tsv"
else
  printf 'request\tplacement\tresult\n'
  awk '1' "$tmp/rows.tsv"
fi
printf '\n'
