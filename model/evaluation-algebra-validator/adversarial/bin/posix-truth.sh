#!/bin/sh
# shellcheck shell=sh
set -eu
input=${1:?truth cases required}
awk -F '\t' -v mutant="${MUTANT:-}" '{if($2=="incomplete")s=(mutant=="EV15"?"FalseByAbsence\tCOMPLETE_ABSENCE":"Unavailable\tINCOMPLETE_INPUT");else if($3=="false")s="FalseExplicit\tEXPLICIT_FALSE";else s="FalseByAbsence\tCOMPLETE_ABSENCE";print $1 "\ttruth\t" s}' "$input" | LC_ALL=C sort
