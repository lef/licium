#!/bin/sh
set -eu

assert_file() {
    expected=$1
    actual=$2
    label=$3
    if ! cmp -s "$expected" "$actual"; then
        diff -u "$expected" "$actual" >&2 || :
        printf 'E170_E177_ASSERTION_FAILED report=%s\n' "$label" >&2
        return 1
    fi
    printf 'PASS %s\n' "$label"
}
