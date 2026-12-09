#!/bin/sh
# shellcheck shell=sh
set -eu
input=${1:?validator cases required}
awk -F '\t' -v mutant="${MUTANT:-}" '{
  if($2=="malformed"){s="Stored";v="rejected";r="DECODE_FAILED"}
  else if($2=="unknown"){s="Stored";v=(mutant=="EV3"?"accepted":"retained");r=(mutant=="EV3"?"ACCEPTED":"UNKNOWN_SCHEMA")}
  else if(mutant=="EV1"&&$4!="sem-v1"){s="WellFormed";v="rejected";r="UNSUPPORTED_SEMANTICS"}
  else if($3=="invalid"||$8=="no"){s="Decoded";v="rejected";r="MISSING_REQUIRED_REF"}
  else if($4!="sem-v1"){s="WellFormed";v="rejected";r="UNSUPPORTED_SEMANTICS"}
  else if($6=="yes"){s="WellFormed";v="rejected";r="NEGATIVE_CYCLE"}
  else if($7>8){s="WellFormed";v="rejected";r="RESOURCE_LIMIT"}
  else if($5!="select"){s="Validated";v="rejected";r="UNSUPPORTED_CAPABILITY"}
  else{s="Validated";v="accepted";r="ACCEPTED"}
  print $1 "\t" s "\t" v "\t" r "\t" (v=="accepted"?1:0)
}' "$input" | LC_ALL=C sort
