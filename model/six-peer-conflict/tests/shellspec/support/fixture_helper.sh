#!/bin/sh
# shellcheck shell=sh

make_object_bundle() {
    _bundle_path="$1"
    printf '%s\n' \
        'def-test	definition	-	-	-	-	-	-	-	compatible' \
        'fact-test	fact	alice	email	alice@example.test	line-email	-	-	-	-' \
        >"$_bundle_path"
}
