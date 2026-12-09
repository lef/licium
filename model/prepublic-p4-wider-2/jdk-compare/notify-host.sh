#!/bin/sh
# Read-only observer of batch-02. No solver and no dispatch capability.
set -eu
export LC_ALL=C
umask 077
d=model/prepublic-p4-wider-2/jdk-compare
b=model/prepublic-p4-wider-2/host/runs/batch-02
sent=$d/notifications-batch-02
client=$1
terminal=$2
test "$HERDR_ENV" = 1
mkdir -p "$sent"
send() {
    current=$("$client" pane get w6:p1 | jq -r '.result.pane | select(.agent=="codex") | .terminal_id') || return 1
    [ "$current" = "$terminal" ] || return 1
    "$client" pane run w6:p1 "$1"
}
while :; do
    for id in serial512 parallel512 parallel768 dup3-long row3-long peer3-long slot3-long; do
        [ -f "$sent/$id" ] && continue
        msg=$(awk -F '\t' -v id="$id" '
          $1==id && NF==16 && $16~/^[a-zA-Z0-9-]+$/ && $15~/^(NA|-?[0-9]+)$/ {
              for(i=9;i<=12;i++) if($i!~/^(NA|[0-9]+)$/) exit 1
              print "C1-4 batch-02 "id": "$16", exit "$15", generated "$9", distinct "$10", queue "$11", depth "$12" ("$13")."
          }' "$b/summary.tsv")
        if [ -n "$msg" ] && send "$msg"; then
            printf '%s\t%s\n' "$(date -u +%FT%TZ)" "$msg" > "$sent/$id"
        fi
    done
    if ! systemctl --user is-active --quiet p4-wider2-batch-02.service; then
        rows=$(awk 'END{print NR-2}' "$b/summary.tsv")
        delivered=$(find "$sent" -maxdepth 1 -type f ! -name final | wc -l)
        if [ "$rows" -eq "$delivered" ] && send "C1-4 batch-02 service ended. $rows post-baseline outcome rows. Check the completion/stop record and any incomplete case in host/runs/batch-02; JDK21 is separately gated."; then
            date -u +%FT%TZ > "$sent/final"
            exit 0
        fi
    fi
    sleep 60
done
