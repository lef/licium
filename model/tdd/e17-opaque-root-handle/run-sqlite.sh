#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
{
    cat "$dir/source.sql"
    cat "$dir/evaluate.sql"
} | sqlite3 -batch -noheader -tabs :memory:
