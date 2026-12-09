# Finite machine-readable fields only. Never print arbitrary input strings.
BEGIN {g=n=q=d="NA"; source="unreported"; complete=violation=err=segv=frame=badflag=0}
function num(x) {gsub(/,/,"",x);return (x~/^[0-9]+$/ && length(x)<=18 ? x : "NA")}
/^Progress\([0-9]+\).* states generated .*distinct states found .*states left on queue\.$/ {
    gsub(/,/,""); d=$1; sub(/^Progress\(/,"",d);sub(/\)$/,"",d); d=num(d)
    for(i=3;i<=NF;i++){
        if($i=="generated") g=num($(i-2))
        if($i=="distinct") n=num($(i-1))
        if($i=="left") q=num($(i-2))
    }
    source="last-progress"; print "progress",g,n,q,d
}
/^[0-9,]+ states generated, [0-9,]+ distinct states found, [0-9,]+ states left on queue\.$/ {
    g=num($1);n=num($4);q=num($8);source="final";d="NA"
}
/^The depth of the complete state graph search is [0-9]+\.$/ {d=$NF;sub(/\.$/,"",d);d=num(d)}
/^Model checking completed\. No error has been found\.$/ {complete=1}
/^Error:/ {err=1}
/^Error: (Invariant|Deadlock|Temporal propert)/ {violation=1}
/SIGSEGV/ {segv=1}
/markWord::displaced_mark_helper/ {frame=1}
/Unrecognized VM option|Unrecognized option|Improperly specified VM option|Could not create the Java Virtual Machine/ {badflag=1}
/^  (calculated \(optimistic\):|based on the actual fingerprints:)/ {
    if($NF ~ /^[0-9]+([.][0-9]+)?([Ee][-+]?[0-9]+)?$/) print ($1=="calculated"?"collision-optimistic":"collision-observed"),$NF
}
END {
    print "counts",g,n,q,d,source
    print "complete",complete
    print "tlc-error",err
    print "model-failure",violation
    print "SIGSEGV",segv
    print "known-markWord-frame",frame
    print "flag-error",badflag
}
