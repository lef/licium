#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?resource cases required}
awk -F '\t' '{n=split($1,x,"-"); k=x[n]; print $1 "\t" (k>8?"resource-limit":"complete")}' "$cases" | LC_ALL=C sort
