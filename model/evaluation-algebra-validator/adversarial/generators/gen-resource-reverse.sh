#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}; cases=${2:?base cases required}; edges=${3:?base edges required}
case $mode in
 cases) awk -F '\t' '{print $1 "-rev\t" $2}' "$cases" | LC_ALL=C sort ;;
 edges) awk -F '\t' '{order[++total]=$1;row[$1,++n[$1]]=$0;if(!seen[$1]++)caseid[++nc]=$1}END{for(j=1;j<=nc;j++){c=caseid[j];for(i=n[c];i;i--){split(row[c,i],x,"\t");print x[1] "-rev\t" x[2] "\t" x[3] "\t" x[4]}}}' "$edges" ;;
 *) exit 64 ;;
esac
