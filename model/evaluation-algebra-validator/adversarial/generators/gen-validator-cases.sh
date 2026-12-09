#!/bin/sh
# shellcheck shell=sh
set -eu
for decode in ok malformed unknown; do
  for structural in ok invalid; do
    for semantics in sem-v1 sem-v2; do
      for capability in select unsupported; do
        for negative in no yes; do
          for size in 1 8 9; do
            for refs in yes no; do
              printf 'v-%s-%s-%s-%s-%s-%s-%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                "$decode" "$structural" "$semantics" "$capability" "$negative" "$size" "$refs" \
                "$decode" "$structural" "$semantics" "$capability" "$negative" "$size" "$refs"
            done
          done
        done
      done
    done
  done
done | LC_ALL=C sort
