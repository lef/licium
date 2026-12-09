#!/bin/sh
set -eu
[ "$#" -eq 1 ] || exit 2
[ ! -e "$1" ] || exit 73
awk '
BEGIN { OFS="\t"; p[0]=1; for(i=1;i<10;i++)p[i]=p[i-1]*2; for(a=0;a<64;a++)for(b=0;b<64;b++){u=uni(a,b,6); for(x=1;x<=5;x++){op=(x==1?"composition":x==2?"fixed_point":x==3?"projection":x==4?"selection":"set_union"); if(eval(op,u)!=uni(eval(op,a),eval(op,b),9))m[op]++}} print "operation","cases","mismatches"; for(x=1;x<=5;x++){op=(x==1?"composition":x==2?"fixed_point":x==3?"projection":x==4?"selection":"set_union");print op,4096,m[op]+0}}
function bit(m,k){return int(m/p[k])%2} function uni(x,y,n,r,k){r=0;for(k=0;k<n;k++)if(bit(x,k)||bit(y,k))r+=p[k];return r}
function edge(m,i,j,k){if(i==j)return 0;if(i==0&&j==1)k=0;else if(i==0&&j==2)k=1;else if(i==1&&j==0)k=2;else if(i==1&&j==2)k=3;else if(i==2&&j==0)k=4;else k=5;return bit(m,k)}
function eval(op,m,r,i,j,k,reach){r=0;if(op=="set_union"){for(i=0;i<3;i++)for(j=0;j<3;j++)if(edge(m,i,j))r+=p[i*3+j];return r}if(op=="selection"||op=="projection"){for(j=0;j<3;j++)if(edge(m,0,j))r+=p[j];return r}if(op=="composition"){for(i=0;i<3;i++)for(k=0;k<3;k++)for(j=0;j<3;j++)if(edge(m,i,j)&&edge(m,j,k)){r+=p[i*3+k];break}return r}delete reach;for(i=0;i<3;i++)for(j=0;j<3;j++)if(edge(m,i,j))reach[i SUBSEP j]=1;for(k=0;k<3;k++)for(i=0;i<3;i++)for(j=0;j<3;j++)if(reach[i SUBSEP k]&&reach[k SUBSEP j])reach[i SUBSEP j]=1;for(i=0;i<3;i++)for(j=0;j<3;j++)if(reach[i SUBSEP j])r+=p[i*3+j];return r}
' >"$1"
