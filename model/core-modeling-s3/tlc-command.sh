#!/bin/sh
# shellcheck shell=sh
# Purpose: put TLC visited-state scratch inside the resource guard's owned TMPDIR.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
jar=${1:?jar required}
config=${2:?config required}
cd "${S3_RUN_DIR:?retained run directory required}"
exec sh "$here/bounded-java.sh" -cp "$jar" tlc2.TLC -workers 1 \
    -fp 0 -seed 1 -fpmem 0.1 -metadir "${TMPDIR:?}/states" \
    -config "$here/$config" "$here/CheckUse.tla"
