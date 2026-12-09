#!/bin/sh
# shellcheck shell=sh
set -eu
root=${1:?adversarial root required}; mode=${2:?receipts or eligibility required}
awk -F '\t' -v mode="$mode" -v mutant="${MUTANT:-}" '
FILENAME==ARGV[1]{d[$1]=$2;sem[$1]=$3;val[$1]=$4;shape[$1]=$5;result[$1]=$6;receipts[$1]=1;next}
FILENAME==ARGV[2]{required[$1 SUBSEP $2]=1;next}
FILENAME==ARGV[3]{finding[$1]=$2;next}
FILENAME==ARGV[4]{produced[$1]=1;next}
FILENAME==ARGV[5]{bval[$1]=$2;bsem[$1]=$3;binding[$1]=1;next}
FILENAME==ARGV[6]{ecap[$1 SUBSEP $2]=1;next}
FILENAME==ARGV[7]{q[++n]=$1;qd[$1]=$2;qsem[$1]=$3;qr[$1]=$4;qb[$1]=$5;qe[$1]=$6;qshape[$1]=$7;next}
END{
 if(mode=="receipts")for(r in receipts)print r "\t" result[r] "\t" finding[r] "\t" (produced[r]?"yes":"no")
 else if(mode=="eligibility")for(i=1;i<=n;i++){x=q[i];r=qr[x];missing=0;for(k in required){split(k,z,SUBSEP);if(z[1]==r&&!ecap[qe[x] SUBSEP z[2]])missing=1}
  if(mutant=="EV17"&&x=="q10"){status="eligible";reason="ACCEPTED"}
  else if(!produced[r]){status="ineligible";reason="RECEIPT_NOT_VALIDATED"}
  else if(result[r]!="accepted"){status="ineligible";reason="RECEIPT_NOT_ACCEPTED"}
  else if(qd[x]!=d[r]){status="ineligible";reason="RECEIPT_DEFINITION_MISMATCH"}
  else if(qsem[x]!=sem[r]&&mutant!="EV19"){status="ineligible";reason="RECEIPT_SEMANTICS_MISMATCH"}
  else if(!binding[qb[x]]){status="ineligible";reason="ACCEPTED_BINDING_MISSING"}
  else if((bval[qb[x]]!=val[r]||bsem[qb[x]]!=sem[r])&&mutant!="EV19"){status="ineligible";reason="VALIDATOR_BINDING_MISMATCH"}
  else if(qshape[x]!=shape[r]){status="ineligible";reason="OUTPUT_SHAPE_MISMATCH"}
  else if(missing){status="ineligible";reason="CAPABILITY_MISSING"}
  else{status="eligible";reason="ACCEPTED"}
  print x "\t" status "\t" reason}
 else exit 64
}' "$root/fixtures/receipt-scalars.tsv" "$root/fixtures/receipt-capabilities.tsv" "$root/fixtures/receipt-findings.tsv" "$root/fixtures/validator-output.tsv" "$root/fixtures/accepted-bindings.tsv" "$root/fixtures/executor-capabilities.tsv" "$root/fixtures/evaluation-requests.tsv" | LC_ALL=C sort
