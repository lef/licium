#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: expose SQLite truth and negative-dependency verdicts as the E128 report
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
exec sh "$root/bin/sqlite-negation.sh"
