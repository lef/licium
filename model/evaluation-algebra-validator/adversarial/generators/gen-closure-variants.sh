#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}
awk -v mode="$mode" '
function emit(id,e,s,d){if(mode=="edges")print id "\t" e "\t" s "\t" d}
function mapped(x,p,  i){for(i=1;i<=3;i++)if(substr("abc",i,1)==x)return substr(p,i,1);return x}
BEGIN{
 split("abc acb bac bca cab cba",perm," ")
 for(mask=0;mask<64;mask++){
  base=sprintf("g-%02d",mask);if(mode=="cases")print base "\t32"
  n=0;for(bit=0;bit<6;bit++)if(int(mask/(2^bit))%2){n++;b[n]=bit;s[n]=substr("aabbcc",bit+1,1);d[n]=substr("bcacab",bit+1,1);emit(base,"e" bit,s[n],d[n])}
  for(pi=1;pi<=6;pi++){id=base "-p" perm[pi];if(mode=="cases")print id "\t32";for(i=1;i<=n;i++)emit(id,"e" b[i],mapped(s[i],perm[pi]),mapped(d[i],perm[pi]))}
  id=base "-rev";if(mode=="cases")print id "\t32";for(i=n;i>=1;i--)emit(id,"e" b[i],s[i],d[i])
  if(n){id=base "-dup-" b[1];if(mode=="cases")print id "\t32";for(i=1;i<=n;i++)emit(id,"e" b[i],s[i],d[i]);emit(id,"dup-e" b[1],s[1],d[1])}
  for(z in b)delete b[z];for(z in s)delete s[z];for(z in d)delete d[z]
 }
 if(mode!="cases"&&mode!="edges")exit 64
}'
