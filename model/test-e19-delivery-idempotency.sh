#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)

if sh "$root/run-experiments.sh" "$root/experiments/e19-delivery-idempotency"
then
    echo 'ok e19-delivery-idempotency-targeted'
else
    status=$?
    printf 'not ok e19-delivery-idempotency-targeted: inner status %s\n' "$status" >&2
    exit 1
fi
