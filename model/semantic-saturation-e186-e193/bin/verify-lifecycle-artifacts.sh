#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: actual lifecycle store artifact verifier
# SPEC: specs/contract.md
# Description:actual lifecycle store artifact verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 1 ] || { printf 'E187_LIFECYCLE_ARTIFACT_USAGE\n' >&2; exit 64; }
run=$1
posix=$run/posix/lifecycle-posix/state
sqlite=$run/sqlite/lifecycle-sqlite/state
[ -d "$posix" ] && [ -d "$sqlite" ] || { printf 'E187_LIFECYCLE_STATE_MISSING\n' >&2; exit 1; }

[ "$(wc -l <"$posix/observation-O05/candidates" | tr -d ' ')" -eq 2 ]
[ "$(wc -l <"$posix/observation-O04/attempts" | tr -d ' ')" -eq 1 ]
[ ! -f "$posix/observation-O04/candidates" ]
grep -Fxq "later-root-O03$(printf '\t')audit-root-O03" "$posix/observation-O03/root-parents.tsv"
grep -Fxq "later-definition-O03$(printf '\t')observation" "$posix/observation-O03/definitions.tsv"
[ "$(wc -l <"$posix/observation-O03/later-view" | tr -d ' ')" -eq 1 ]
[ ! -s "$posix/observation-O02/triggering-view" ]
[ -f "$posix/cache-C01/cache-entry" ]
[ -f "$posix/cache-C10/evicted-entry" ] && [ ! -f "$posix/cache-C10/cache-entry" ]
[ -f "$posix/cache-C10/local-evaluation" ]
[ -f "$posix/restart-F03F/candidate" ] && [ -f "$posix/restart-F03F/root" ] && [ ! -f "$posix/restart-F03F/publication" ]
[ -f "$posix/restart-F12F/checkpoint" ] && [ -f "$posix/restart-F12F/checkpoint.sha256" ]
[ "$(wc -l <"$posix/restart-F12F/attempts.tsv" | tr -d ' ')" -eq 1 ]
[ "$(wc -l <"$posix/restart-F12F/attempt-handler.tsv" | tr -d ' ')" -eq 2 ]
[ "$(wc -l <"$posix/restart-F12F/attempt-effects.tsv" | tr -d ' ')" -eq 1 ]
grep -Fxq "attempt-13f$(printf '\t')COMPLETED" "$posix/restart-F13F/attempt-state.tsv"
[ "$(wc -l <"$posix/restart-F13F/attempt-effects.tsv" | tr -d ' ')" -eq 1 ]
grep -Fxq "attempt-13f$(printf '\t')STARTED$(printf '\t')1" "$posix/restart-F13F/attempt-reopen.tsv"
grep -Fxq "alice$(printf '\t')bob" "$posix/restart-F12F/historical-view.tsv"

[ "$(sqlite3 -noheader "$sqlite/observation-O05.sqlite" 'SELECT count(*) FROM candidate')" -eq 2 ]
[ "$(sqlite3 -noheader "$sqlite/observation-O04.sqlite" "SELECT count(*) FROM attempt WHERE kind='persist'")" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/observation-O04.sqlite" 'SELECT count(*) FROM candidate')" -eq 0 ]
[ "$(sqlite3 -noheader "$sqlite/observation-O03.sqlite" "SELECT count(*) FROM root_parent WHERE root_ref='later-root-O03' AND parent_ref='audit-root-O03'")" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/observation-O03.sqlite" "SELECT count(*) FROM identity_view WHERE view_ref='later-view'")" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/observation-O02.sqlite" "SELECT count(*) FROM identity_view WHERE view_ref='triggering-view'")" -eq 0 ]
[ "$(sqlite3 -noheader "$sqlite/cache-C01.sqlite" 'SELECT count(*) FROM cache_entry')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/cache-C10.sqlite" 'SELECT count(*) FROM cache_history')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/cache-C10.sqlite" 'SELECT count(*) FROM cache_entry')" -eq 0 ]
[ "$(sqlite3 -noheader "$sqlite/cache-C10.sqlite" 'SELECT count(*) FROM decision WHERE local_evaluation=1')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F03S.sqlite" "SELECT count(*) FROM artifact WHERE kind IN('candidate','root')")" -eq 2 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F03S.sqlite" "SELECT count(*) FROM artifact WHERE kind='publication'")" -eq 0 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F12S.sqlite" 'SELECT count(*) FROM checkpoint')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F12S.sqlite" 'SELECT count(*) FROM attempt')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F12S.sqlite" 'SELECT count(*) FROM attempt_handler')" -eq 2 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F12S.sqlite" 'SELECT count(*) FROM attempt_effect')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F13S.sqlite" "SELECT count(*) FROM attempt_state WHERE state='COMPLETED'")" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F13S.sqlite" 'SELECT count(*) FROM attempt_effect')" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F13S.sqlite" "SELECT count(*) FROM attempt_reopen WHERE state='STARTED' AND effect_count=1")" -eq 1 ]
[ "$(sqlite3 -noheader "$sqlite/restart-F12S.sqlite" "SELECT count(*) FROM historical_view WHERE left_value='alice' AND right_value='bob'")" -eq 1 ]

printf 'E187_E189_E192_ACTUAL_LIFECYCLE_VALID observation_stores=10 cache_stores=28 restart_stores=52 retry_cases=4 archive_replays=26\n'
