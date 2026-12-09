#!/bin/sh
# Tab-separated count ledger. A timed-out Search has no final TLC counts.
set -eu
dir=${1:-model/prepublic-p4-wider/runs}
printf 'case\tgenerated\tdistinct\tqueue\tdepth\tcounts_from\twall_s\tlimit_s\texit\tdisposition\n'
for c in N Peer3 Slot3 Row3 Row3-long Dup2 Dup3 Dup4; do
    d=$dir/$c
    [ -f "$d/exit" ] || continue
    awk -v c="$c" -v rc="$(cat "$d/exit")" -v t="$(cat "$d/elapsed-seconds")" \
        -v cap="$(cat "$d/limit-seconds")" '
      BEGIN { OFS="\t"; g=n=q=depth="NA"; origin="unreported" }
      /^Progress\([0-9]+\).* states generated/ {
        line=$0; gsub(/,/, "", line)
        depth=line; sub(/^Progress\(/, "", depth); sub(/\).*/, "", depth)
        count=split(line, f, " ")
        for(i=1;i<=count;i++){
          if(f[i]=="generated") g=f[i-2]
          if(f[i]=="distinct") n=f[i-1]
          if(f[i]=="left") q=f[i-2]
        }
        origin="last-progress"
      }
      /^[0-9,]+ states generated, [0-9,]+ distinct states found, [0-9,]+ states left on queue\.$/ {
        g=$1; n=$4; q=$8; gsub(/,/, "", g); gsub(/,/, "", n); gsub(/,/, "", q)
        depth="NA"; origin="final"
      }
      /^The depth of the complete state graph search is / { depth=$NF; sub(/\.$/, "", depth) }
      /^Model checking completed. No error has been found\./ { good=1 }
      /^Error: Invariant .* is violated\./ { violation=1 }
      /^#  SIGSEGV / { segv=1 }
      END {
        status=(violation ? "invariant-violation" : (rc==0 && good && origin=="final" && q==0 ? "exhausted" :
                (rc==124 ? "wall-timeout" : (rc==134 && segv ? "jvm-fatal-SIGSEGV" : "other-stop"))))
        print c,g,n,q,depth,origin,t,cap,rc,status
      }' "$d/stdout"
done
