#!/bin/sh
# shellcheck shell=sh
set -eu
mode=${1:?cases or edges required}; cases=${2:?base cases required}; edges=${3:?base edges required}
case $mode in
 cases) awk '{print $1 "-swap"}' "$cases" | LC_ALL=C sort ;;
 edges) awk -F '\t' 'function sw(x){return x=="a"?"b":x=="b"?"a":x}{print $1 "-swap\t" sw($2) "\t" sw($3) "\t" $4}' "$edges" | LC_ALL=C sort ;;
 *) exit 64 ;;
esac
