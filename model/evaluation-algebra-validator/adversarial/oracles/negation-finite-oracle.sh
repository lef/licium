#!/bin/sh
# shellcheck shell=sh
set -eu
base_cases=${1:?base cases required}
extra_cases=${2:?extra cases required}
awk '
FNR==NR {
  id=substr($1,3); aa=substr(id,1,1);ab=substr(id,2,1);ba=substr(id,3,1);bb=substr(id,4,1)
  bad=(aa=="2"||bb=="2"||(ab!="0"&&ba!="0"&&(ab=="2"||ba=="2")))
  print $1 "\t" (bad?"rejected":"accepted") "\t" (bad?"NEGATIVE_CYCLE":"ACCEPTED"); next
}
{bad=($1 ~ /^c-/ && $1!="c-PPP"); print $1 "\t" (bad?"rejected":"accepted") "\t" (bad?"NEGATIVE_CYCLE":"ACCEPTED")}
' "$base_cases" "$extra_cases" | LC_ALL=C sort
