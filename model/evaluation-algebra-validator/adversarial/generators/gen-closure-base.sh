#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}
awk -v mode="$mode" 'BEGIN {
  src[0]="a"; dst[0]="b"; src[1]="a"; dst[1]="c"; src[2]="b"; dst[2]="a"
  src[3]="b"; dst[3]="c"; src[4]="c"; dst[4]="a"; src[5]="c"; dst[5]="b"
  for (mask=0; mask<64; mask++) {
    case_id=sprintf("g-%02d",mask)
    if (mode=="cases") print case_id "\t32"
    else if (mode=="edges") {for (bit=0; bit<6; bit++) if (int(mask/(2^bit))%2)
      print case_id "\te" bit "\t" src[bit] "\t" dst[bit]}
    else exit 64
  }
}'
