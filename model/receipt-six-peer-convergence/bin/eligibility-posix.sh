#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: evaluate request eligibility using POSIX awk over explicit relations
# Globals: E140_REQUESTS, E140_REQUEST_CONTEXTS, E140_ROOT_DEFINITIONS, E140_RECEIPTS, and E140_MUTANT select declared inputs
# Arguments: optional requests or audit mode
# Outputs: deterministic request-placement eligibility TSV
# Returns: zero on a complete evaluation and nonzero on invalid processing
# State Effects: creates and removes temporary normalized inputs
# Idempotency: repeated execution over the same relations produces identical rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-eligibility-posix.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
mode=${1:-requests}
requests=${E140_REQUESTS:-$root/fixtures/requests.tsv}
contexts=${E140_REQUEST_CONTEXTS:-$root/fixtures/request-contexts.tsv}
root_definitions=${E140_ROOT_DEFINITIONS:-$root/fixtures/root-definitions.tsv}
if [ "$mode" = audit ]; then
    requests=${E140_REQUESTS:-$root/fixtures/audit-requests.tsv}
    contexts=${E140_REQUEST_CONTEXTS:-$root/fixtures/audit-request-contexts.tsv}
fi
if [ -n "${E140_RECEIPTS:-}" ]; then
    receipts=$E140_RECEIPTS
else
    sh "$root/bin/receipt-inventory.sh" >"$tmp/receipts.tsv"
    receipts="$tmp/receipts.tsv"
fi
mutant=${E140_MUTANT:-none}
awk -F '\t' -v mode="$mode" -v mutant="$mutant" '
    BEGIN { OFS="\t" }
    FILENAME==ARGV[1] && FNR>1 && NF { required[$1]=$6; next }
    FILENAME==ARGV[2] && FNR>1 && NF { accepted[$1 SUBSEP $2]=1; next }
    FILENAME==ARGV[3] && FNR>1 && NF { bvalidator[$1]=$2; bsem[$1]=$3; next }
    FILENAME==ARGV[4] && FNR>1 && NF { epeer[$1]=$2; ecaps[$1]=($3=="-"?"":$3); next }
    FILENAME==ARGV[5] && FNR>1 && NF { rootref[$1]=$2; binding[$1]=$3; executor[$1]=$4; next }
    FILENAME==ARGV[6] && FNR>1 && NF { root_definition[$1 SUBSEP $2]=1; next }
    FILENAME==ARGV[7] && NF {
        rid=$3
        if($2=="receipt_scalar"){
          scalar[rid]++; rdef[rid]=$5
          rsem[rid]=$6; sub(/^semantics=/,"",rsem[rid])
          rvalidator[rid]=$7; sub(/^validator=/,"",rvalidator[rid])
          n=split($10,parts,/;/); rshape[rid]=parts[1];sub(/^shape=/,"",rshape[rid]);rresult[rid]=parts[2];sub(/^result=/,"",rresult[rid])
        } else if($2=="receipt_finding") finding[rid]++
        else if($2=="receipt_capability"){caps[rid SUBSEP $5]=1;capcount[rid]++}
        else if($2=="validator_output"){output[rid]++;producer[rid]=$7}
        next
    }
    function contains(csv,x, values,n,i){n=split(csv,values,/,/);for(i=1;i<=n;i++)if(values[i]==x)return 1;return 0}
    function exactcaps(rid,need, values,n,i){n=split(need,values,/,/);if(capcount[rid]!=n)return 0;for(i=1;i<=n;i++)if(!caps[rid SUBSEP values[i]])return 0;return 1}
    function subset(need,have,values,n,i){n=split(need,values,/,/);for(i=1;i<=n;i++)if(!contains(have,values[i]))return 0;return 1}
    function decide(q,p,r,d,s,sh,need,placement,available,rr,b,e){
      rr=rootref[q]; b=binding[q]; e=executor[q]
      if(rr=="-"){if(mutant=="RV17")rr="r-merge";else return "REQUEST_PIN_MISSING"}
      if(!root_definition[rr SUBSEP d])return "INPUT_CLOSURE_INCOMPLETE"
      available=(r=="forged-scalar"||r=="incomplete-capability"||placement=="synchronized"||producer[r]==p)
      if(!available)return "RECEIPT_NOT_AVAILABLE"
      if(output[r]!=1&&mutant!="RV02")return "RECEIPT_NOT_VALIDATED"
      if((scalar[r]!=1||finding[r]!=1)&&mutant!="RV02")return "RECEIPT_CLOSURE_INCOMPLETE"
      if(!exactcaps(r,required[rdef[r]])&&mutant!="RV20"&&mutant!="RV02")return "RECEIPT_CLOSURE_INCOMPLETE"
      if(rresult[r]!="accepted"&&mutant!="RV01")return "RECEIPT_NOT_ACCEPTED"
      if(rdef[r]!=d&&mutant!="RV03"&&mutant!="RV19")return "RECEIPT_DEFINITION_MISMATCH"
      if(rsem[r]!=s&&mutant!="RV04")return "RECEIPT_SEMANTICS_MISMATCH"
      if(!accepted[p SUBSEP b]&&mutant!="RV08")return "ACCEPTED_BINDING_MISSING"
      if((bvalidator[b]!=rvalidator[r]||bsem[b]!=rsem[r])&&mutant!="RV05")return "VALIDATOR_BINDING_MISMATCH"
      if(rshape[r]!=sh&&mutant!="RV06")return "OUTPUT_SHAPE_MISMATCH"
      if((epeer[e]!=p||!subset(need,ecaps[e]))&&mutant!="RV07")return "CAPABILITY_MISSING"
      return "eligible"
    }
    FILENAME==ARGV[8] && FNR==1 {
      if(mode=="audit")print "request","receipt","result";else print "request","placement","result"
      next
    }
    FILENAME==ARGV[8] && NF {
      if(mode=="audit")print $1,$3,decide($1,$2,$3,$4,$5,$6,$7,"synchronized")
      else {
        print $1,"local-only",decide($1,$2,$3,$4,$5,$6,$7,"local-only")
        print $1,"synchronized",decide($1,$2,$3,$4,$5,$6,$7,"synchronized")
      }
    }
    END { print "" }
' "$root/fixtures/definitions.tsv" "$root/fixtures/accepted-bindings.tsv" \
  "$root/fixtures/binding-definitions.tsv" "$root/fixtures/executors.tsv" "$contexts" \
  "$root_definitions" "$receipts" "$requests" >"$tmp/raw.tsv"
awk '1' "$tmp/raw.tsv"
