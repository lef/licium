#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: exercise ambient-head, lexical-collapse, and Receipt-tip controls
# Globals: E140_MUTANT may select RV13, RV17, or RV18
# Arguments: eligibility report and fresh tips-control work directory
# Outputs: deterministic tip-control TSV
# Returns: zero on complete control evaluation and nonzero on missing evidence
# State Effects: creates temporary mutated tip inputs under the work directory
# Idempotency: a fresh work directory yields the same normalized controls
set -eu
eligibility=${1:?eligibility required}
work=${2:?work required}
mkdir -p "$work"
cat >"$work/roots.tsv" <<'ROWS'
r0	-
r-left	r0
r-right	r0
r-unrelated	r0
r-merge	r-left,r-right
ROWS
compute_tips() {
    published="$1"
    if [ "${E140_MUTANT:-none}" = RV18 ]; then
        printf '%s\n' "$published" | tr ',' '\n' | LC_ALL=C sort | tail -n 1
        return
    fi
    awk -F '\t' -v pubs="$published" '
      BEGIN{n=split(pubs,p,/,/);for(i=1;i<=n;i++)published[p[i]]=1}
      {parents[$1]=$2; root[$1]=1}
      END{
        for(r in published){q[1]=r;head=1;tail=1;seen[r]=1
          while(head<=tail){x=q[head++];m=split(parents[x],parent_parts,/,/);for(j=1;j<=m;j++)if(parent_parts[j]!="-"&&parent_parts[j]!=""&&!seen[parent_parts[j]]){seen[parent_parts[j]]=1;q[++tail]=parent_parts[j]}}
          for(seen_root in seen)if(seen_root!=r)ancestor[seen_root]=1
          delete seen;delete q
        }
        for(r in published)if(!ancestor[r])out[++k]=r
        for(i=1;i<=k;i++)for(j=i+1;j<=k;j++)if(out[i]>out[j]){t=out[i];out[i]=out[j];out[j]=t}
        for(i=1;i<=k;i++)printf "%s%s",(i>1?",":""),out[i]
        print ""
      }' "$work/roots.tsv"
}
missing=$(awk -F '\t' '$1=="Q19"&&$2=="synchronized"{print $3}' "$eligibility")
printf 'case\ttips\tmissing_pin_result\n'
printf 'pre-merge\t%s\t%s\n' "$(compute_tips r-left,r-right)" "$missing"
printf 'unrelated-published\t%s\t%s\n' "$(compute_tips r-left,r-right,r-unrelated)" "$missing"
printf 'valid-merge\t%s\t%s\n' "$(compute_tips r-left,r-right,r-merge)" "$missing"
# The normal selector receives only published Roots. RV13 mutates that decision
# to feed every stored Object, including a Receipt, into tip derivation.
receipt_published=r-left,r-right,r-merge
[ "${E140_MUTANT:-none}" != RV13 ] || receipt_published="$receipt_published,receipt-left-b-v2"
printf 'receipt-injected\t%s\t%s\n' "$(compute_tips "$receipt_published")" "$missing"
printf '\n'
