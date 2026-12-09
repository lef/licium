#!/bin/sh
# Independent readback of finished cases, from repo root. No new TLC invocation.
set -eu
export LC_ALL=C
d=model/prepublic-multihead-liveness
b=$d/runs/fair-01
test -f "$b/results.tsv"
sha256sum --quiet -c "$b/input.sha256"
printf '%s\n' 'case	observed	generated	distinct	queue	search_depth	depth_basis	last_trace_state	count_basis	exit	dispatch_wall_s	child_cap_s'
awk 'NR>1' "$b/results.tsv" | while read -r name rc wall cap classified; do
  case "$name" in versions-*|published-*) ;; *) exit 65;; esac
  awk -v c="$name" -v rc="$rc" -v wall="$wall" -v cap="$cap" -v expected="$classified" '
    BEGIN {OFS="\t";g=n=q=d=trace="NA";dk=kind="unreported"}
    /^Progress\([0-9]+\).*states generated/ {
      line=$0;gsub(/,/,"",line);d=line;sub(/^Progress\(/,"",d);sub(/\).*/,"",d)
      k=split(line,a," ");for(i=1;i<=k;i++){if(a[i]=="generated")g=a[i-2];if(a[i]=="distinct")n=a[i-1];if(a[i]=="left")q=a[i-2]}
      kind=dk="progress"
    }
    /^[0-9,]+ states generated, [0-9,]+ distinct states found, [0-9,]+ states left on queue\./ {
      g=$1;n=$4;q=$8;gsub(/,/,"",g);gsub(/,/,"",n);gsub(/,/,"",q);kind="last-summary"
    }
    /^The depth of the complete state graph search is /{d=$NF;sub(/\.$/,"",d);dk="TLC-summary"}
    /^State [0-9]+:/ {v=$2;sub(/:/,"",v);trace=v}
    /Checking temporal properties for the complete state space/{temporal=1}
    /Model checking completed. No error has been found/{ok=1}
    /Invariant NoPluralFinish is violated/{plural=1}
    /Temporal properties were violated/{badlive=1}
    /Back to state|[Ss]tuttering/{loop=1}
    END {
      obs="unexpected"
      if(rc==0 && temporal && ok && kind=="last-summary" && q==0){obs="exhausted";kind="final"}
      else if(rc!=0 && rc!=124 && plural && trace!="NA"){obs="plural-witness"}
      else if(rc!=0 && rc!=124 && badlive && loop && trace!="NA"){obs="liveness-counterexample"}
      else if(rc==124)obs="timeout"
      print c,obs,g,n,q,d,dk,trace,kind,rc,wall,cap
      if(obs!=expected || obs=="unexpected")exit 1
    }
  ' "$b/$name/stdout"
done
