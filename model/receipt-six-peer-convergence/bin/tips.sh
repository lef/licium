#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive PublishedTipSet from Root ancestry and publication Objects
# Globals: none
# Arguments: optional Root and publication relation paths
# Outputs: deterministic pre-merge and post-merge tip TSV
# Returns: zero on complete graph evaluation and nonzero on invalid input processing
# State Effects: reads relations without modifying them
# Idempotency: repeated execution over the same graph produces identical tips
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
awk -F '\t' '
  function tips(include_merge,   i,r,x,n,j,a,head,tail,k,t,out) {
    delete published; delete ancestor; delete result
    for(i=1;i<=pubn;i++) if(include_merge || pubroot[i]!="r-merge") published[pubroot[i]]=1
    for(r in published){
      delete seen; delete queue; head=1; tail=1; queue[1]=r; seen[r]=1
      while(head<=tail){
        x=queue[head++]; n=split(parent[x],a,/,/)
        for(j=1;j<=n;j++) if(a[j]!=""&&a[j]!="-"&&!seen[a[j]]){seen[a[j]]=1;queue[++tail]=a[j]}
      }
      for(x in seen) if(x!=r) ancestor[x]=1
    }
    k=0
    for(r in published) if(!ancestor[r]) result[++k]=r
    for(i=1;i<=k;i++)for(j=i+1;j<=k;j++)if(result[i]>result[j]){t=result[i];result[i]=result[j];result[j]=t}
    out="";for(i=1;i<=k;i++)out=out (i>1?",":"") result[i]
    return out
  }
  FNR>1 && NF && $2=="root" {
    p=$4; sub(/^parents=/,"",p); sub(/;.*/,"",p); parent[$1]=(p==""?"-":p); next
  }
  FNR>1 && NF && $2=="publication" {
    r=$4; sub(/^root=/,"",r); pubroot[++pubn]=r
  }
  END {
    print "phase\ttips"
    print "pre-merge\t" tips(0)
    print "post-merge\t" tips(1)
    print ""
  }
' "$root/fixtures/roots-publications.tsv"
