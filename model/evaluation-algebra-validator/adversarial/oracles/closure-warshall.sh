#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?closure cases required}
edges=${2:?closure edges required}
awk -F '\t' '
FNR==NR {cases[$1]=1; next}
{edge[$1 SUBSEP $3 SUBSEP $4]=1}
END {
  node[1]="a";node[2]="b";node[3]="c"
  for(c in cases){for(z in reach)delete reach[z];for(k in edge){split(k,x,SUBSEP);if(x[1]==c)reach[x[2] SUBSEP x[3]]=1}
    for(m=1;m<=3;m++)for(i=1;i<=3;i++)for(j=1;j<=3;j++)if(reach[node[i] SUBSEP node[m]]&&reach[node[m] SUBSEP node[j]])reach[node[i] SUBSEP node[j]]=1
    for(k in reach)if(reach[k]){split(k,x,SUBSEP);print c "\trelation\t" x[1] "\t" x[2]}
    print c "\tstatus\t-\tcomplete"
  }
}' "$cases" "$edges" | LC_ALL=C sort
