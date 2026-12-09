#!/bin/sh
# shellcheck shell=sh
set -eu
input=${1:?validator cases required}
awk -F '\t' '{
  if($2=="malformed"){stage="Stored";verdict="rejected";reason="DECODE_FAILED"}
  else if($2=="unknown"){stage="Stored";verdict="retained";reason="UNKNOWN_SCHEMA"}
  else if($3=="invalid"||$8=="no"){stage="Decoded";verdict="rejected";reason="MISSING_REQUIRED_REF"}
  else if($4!="sem-v1"){stage="WellFormed";verdict="rejected";reason="UNSUPPORTED_SEMANTICS"}
  else if($6=="yes"){stage="WellFormed";verdict="rejected";reason="NEGATIVE_CYCLE"}
  else if($7>8){stage="WellFormed";verdict="rejected";reason="RESOURCE_LIMIT"}
  else if($5!="select"){stage="Validated";verdict="rejected";reason="UNSUPPORTED_CAPABILITY"}
  else{stage="Validated";verdict="accepted";reason="ACCEPTED"}
  print $1 "\t" stage "\t" verdict "\t" reason "\t" (verdict=="accepted"?1:0)
}' "$input" | LC_ALL=C sort
