#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/resource-guard.md
# Description: run one test command at low priority and stop only its owned session before host pressure becomes dangerous
# Globals: E140_GUARD_* variables configure documented guard limits
# Arguments: guard work directory followed by a command and its arguments
# Outputs: command log plus stable guard success, refusal, abort, or leak markers
# Returns: the command status, 75 on guarded abort, 76 on unsafe start, or nonzero on contract failure
# State Effects: creates guard artifacts and may signal only processes in the owned session
# Idempotency: each invocation requires its own work directory and leaves unrelated state unchanged
set -eu

work=${1:?guard work directory required}
shift
[ "$#" -gt 0 ] || { printf '%s\n' E140_GUARD_COMMAND_MISSING >&2; exit 64; }
mkdir -p "$work/tmp"
metrics="$work/resource-metrics.tsv"
log="$work/command.log"
reason_file="$work/abort-reason"
: >"$reason_file"

interval=${E140_GUARD_INTERVAL_SECONDS:-5}
breach_limit=${E140_GUARD_BREACH_SAMPLES:-3}
timeout=${E140_GUARD_TIMEOUT_SECONDS:-600}
min_mem_pct=${E140_GUARD_MIN_MEM_AVAILABLE_PCT:-15}
max_tasks=${E140_GUARD_MAX_TASKS:-96}
max_tmp_kb=${E140_GUARD_MAX_TMP_KB:-1048576}
max_swap_delta=${E140_GUARD_MAX_SWAP_PAGES_DELTA:-0}
max_mem_psi=${E140_GUARD_MAX_MEMORY_FULL_AVG10_X100:-100}
max_io_psi=${E140_GUARD_MAX_IO_FULL_AVG10_X100:-500}

cores=$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf 2)
if [ -n "${E140_GUARD_MAX_LOAD_X100+x}" ]; then
    max_load=$E140_GUARD_MAX_LOAD_X100
else
    max_load=$((cores * 75))
    [ "$max_load" -ge 200 ] || max_load=200
    [ "$max_load" -le 600 ] || max_load=600
fi

load_x100() {
    awk '{ split($1,a,/\./); f=(a[2] "00"); print (a[1]*100)+substr(f,1,2) }' /proc/loadavg
}
mem_available_pct() {
    awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {if(t>0) print int(a*100/t); else print 0}' /proc/meminfo
}
swap_pages() {
    awk '/^pswpin / {i=$2} /^pswpout / {o=$2} END {print i+o+0}' /proc/vmstat
}
psi_x100() {
    _file="$1"
    [ -r "$_file" ] || { printf 0; return; }
    awk '$1=="full" {for(i=1;i<=NF;i++) if($i ~ /^avg10=/) {sub(/^avg10=/,"",$i); split($i,a,/\./); f=(a[2] "00"); print (a[1]*100)+substr(f,1,2); exit}} END {if(NR==0) print 0}' "$_file"
}
owned_tasks() {
    ps -eo sid= | awk -v sid="$1" '$1==sid {n++} END {print n+0}'
}
tmp_kb() {
    du -sk "$work/tmp" 2>/dev/null | awk '{print $1+0}'
}
clear_owned_tmp() {
    find "$work/tmp" -mindepth 1 -delete 2>/dev/null || true
}
stop_owned() {
    _signal="$1"
    ps -eo sid=,pid= | awk -v sid="$sid" '$1==sid {print $2}' |
    while IFS= read -r owned_pid; do
        [ -n "$owned_pid" ] && kill -"$_signal" "$owned_pid" 2>/dev/null || true
    done
}
cleanup_signal() {
    if [ -n "${pid:-}" ] && kill -0 "$pid" 2>/dev/null; then
        stop_owned TERM
        sleep 1
        stop_owned KILL
    fi
}
trap 'cleanup_signal; exit 130' HUP INT TERM

pre_load=$(load_x100)
pre_mem=$(mem_available_pct)
if [ "$pre_load" -gt "$max_load" ] || [ "$pre_mem" -lt "$min_mem_pct" ]; then
    printf 'E140_GUARD_START_REFUSED\tload_x100=%s\tmax_load_x100=%s\tmem_available_pct=%s\n'         "$pre_load" "$max_load" "$pre_mem" >&2
    exit 76
fi

printf 'elapsed_s\tload_x100\tmem_available_pct\tswap_delta_pages\tmemory_full_avg10_x100\tio_full_avg10_x100\towned_tasks\ttmp_kb\tbreach\n' >"$metrics"
start=$(date +%s)
previous_swap=$(swap_pages)
breaches=0

if command -v ionice >/dev/null 2>&1; then
    TMPDIR="$work/tmp" ionice -c 3 nice -n 15 setsid "$@" >"$log" 2>&1 &
else
    TMPDIR="$work/tmp" nice -n 15 setsid "$@" >"$log" 2>&1 &
fi
pid=$!
sid=$pid

while kill -0 "$pid" 2>/dev/null; do
    sleep "$interval"
    now=$(date +%s)
    elapsed=$((now-start))
    load=$(load_x100)
    mem=$(mem_available_pct)
    current_swap=$(swap_pages)
    swap_delta=$((current_swap-previous_swap))
    previous_swap=$current_swap
    mem_psi=$(psi_x100 /proc/pressure/memory)
    io_psi=$(psi_x100 /proc/pressure/io)
    tasks=$(owned_tasks "$sid")
    disk=$(tmp_kb)
    breach=0
    reason=
    if [ "$elapsed" -gt "$timeout" ]; then breach=1; reason=TIMEOUT
    elif [ "$load" -gt "$max_load" ]; then breach=1; reason=LOAD
    elif [ "$mem" -lt "$min_mem_pct" ]; then breach=1; reason=MEM_AVAILABLE
    elif [ "$swap_delta" -gt "$max_swap_delta" ]; then breach=1; reason=SWAP_ACTIVITY
    elif [ "$mem_psi" -gt "$max_mem_psi" ]; then breach=1; reason=MEMORY_PSI
    elif [ "$io_psi" -gt "$max_io_psi" ]; then breach=1; reason=IO_PSI
    elif [ "$tasks" -gt "$max_tasks" ]; then breach=1; reason=TASKS
    elif [ "$disk" -gt "$max_tmp_kb" ]; then breach=1; reason=TMP_BUDGET
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n'         "$elapsed" "$load" "$mem" "$swap_delta" "$mem_psi" "$io_psi" "$tasks" "$disk" "$breach" >>"$metrics"
    if [ "$breach" -eq 1 ]; then
        breaches=$((breaches+1))
        printf '%s\n' "$reason" >"$reason_file"
    else
        breaches=0
        : >"$reason_file"
    fi
    if [ "$elapsed" -gt "$timeout" ] || [ "$breaches" -ge "$breach_limit" ]; then
        stop_owned TERM
        grace=0
        while kill -0 "$pid" 2>/dev/null && [ "$grace" -lt 5 ]; do sleep 1; grace=$((grace+1)); done
        kill -0 "$pid" 2>/dev/null && stop_owned KILL
        set +e
        wait "$pid"
        set -e
        remaining=$(owned_tasks "$sid")
        settle=0
        while [ "$remaining" -gt 0 ] && [ "$settle" -lt 5 ]; do
            sleep 1
            settle=$((settle+1))
            remaining=$(owned_tasks "$sid")
        done
        [ "$remaining" -eq 0 ] || {
            printf 'E140_GUARD_PROCESS_LEAK\tsid=%s\tcount=%s\n' "$sid" "$remaining" >&2
            exit 1
        }
        clear_owned_tmp
        awk '1' "$log"
        reason=$(sed -n '1p' "$reason_file")
        printf 'E140_RESOURCE_GUARD_ABORTED\treason=%s\tsid=%s\n' "${reason:-UNKNOWN}" "$sid" >&2
        exit 75
    fi
done

set +e
wait "$pid"
status=$?
set -e
awk '1' "$log"
remaining=$(owned_tasks "$sid")
[ "$remaining" -eq 0 ] || {
    stop_owned TERM
    printf 'E140_GUARD_PROCESS_LEAK\tsid=%s\tcount=%s\n' "$sid" "$remaining" >&2
    exit 1
}
clear_owned_tmp
printf 'E140_RESOURCE_GUARD_VALID\tsid=%s\tremaining=0\n' "$sid"
exit "$status"
