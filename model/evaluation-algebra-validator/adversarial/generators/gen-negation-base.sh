#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}
awk -v mode="$mode" 'BEGIN {
  rule[0]="a"; dep[0]="a"; rule[1]="a"; dep[1]="b"; rule[2]="b"; dep[2]="a"; rule[3]="b"; dep[3]="b"
  for (n=0; n<81; n++) {
    x=n; id=""
    for (p=3; p>=0; p--) {pow=3^p; digit=int(x/pow); x-=digit*pow; id=id digit}
    case_id="n-" id
    if (mode=="cases") print case_id
    else if (mode=="edges") {
      for (p=0; p<4; p++) {digit=substr(id,p+1,1); if (digit!="0")
        print case_id "\t" rule[p] "\t" dep[p] "\t" (digit=="1"?"positive":"negative")}
    } else exit 64
  }
}'
