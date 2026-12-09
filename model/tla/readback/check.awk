# POSIX awk reader for one complete saved TLC attempt record.
function die(message) { print "readback: " kind ": " message > "/dev/stderr"; exit 1 }
function tokens(s,    t,x) {
    t=""
    while (match(s, /"[^"]+"/)) {
        x=substr(s,RSTART+1,RLENGTH-2)
        t=t (t=="" ? "" : ",") x
        s=substr(s,RSTART+RLENGTH)
    }
    return t
}
function rowids(s,    t,x) {
    t=""
    while (match(s, /<< "[^"]+"/)) {
        x=substr(s,RSTART+4,RLENGTH-5)
        t=t (t=="" ? "" : ",") x
        s=substr(s,RSTART+RLENGTH)
    }
    return t
}
function need(got,want,label) { if (got != want) die(label " mismatch: " got) }
function flush() { if (field != "") values[field]=block; field=""; block="" }
BEGIN { FS=""; full="def-compatible,def-resolution,def-strict,def-unique,g0,r0,r-d,r-e,u-d,u-e"; members="def-compatible,def-resolution,def-strict,def-unique,g0,u-d,u-e" }
NR==1 {
    if (kind=="healthy-d") need($0,"/\\ dFirstAttempt = [ phase |-> \"done\",","slot")
    else if (kind=="healthy-e") need($0,"/\\ eFirstAttempt = [ phase |-> \"done\",","slot")
    else if (kind=="borrowed-u-e") need($0,"/\\ dFirstAttempt = [ phase |-> \"done\",","slot")
    else die("unknown case")
}
/^  [A-Za-z][A-Za-z]* \|->/ {
    flush()
    field=$0
    sub(/^  /,"",field)
    sub(/ \|->.*/,"",field)
    block=$0 "\n"
    next
}
{ if (field != "") block=block $0 "\n" }
END {
    if (failed) exit 1
    flush()
    if (kind=="borrowed-u-e") {
        need(tokens(values["localAtResolveIds"]),"def-compatible,def-resolution,def-strict,def-unique,g0,r0,r-d,u-d,r-e","local cut")
        need(tokens(values["localMissingMembers"]),"u-e","missing member")
        need(tokens(values["remoteAtResolveIds"]),"def-compatible,def-resolution,def-strict,def-unique,g0,r0,r-e,u-e","remote inventory")
        need(tokens(values["borrowedIds"]),"u-e","borrowed identity")
        need(rowids(values["borrowedRows"]),"u-e","borrowed whole row")
    } else {
        need(tokens(values["localAtResolveIds"]),"def-compatible,def-resolution,def-strict,def-unique,g0,r0,r-d,u-d,r-e,u-e","local cut")
        need(tokens(values["localMissingMembers"]),"","missing member")
        need(values["borrowedIds"],"  borrowedIds |-> NoRecord,\n","borrowed identity")
        need(values["borrowedRows"],"  borrowedRows |-> NoRecord,\n","borrowed rows")
    }
    need(rowids(values["consumedRootRows"]),"r-d,r-e","consumed Roots")
    need(rowids(values["consumedMemberRows"]),members,"consumed whole members")
    need(tokens(values["consumedMemberIds"]),members,"consumed member IDs")
    need(values["resultRelation"],"  resultRelation |->\n      { <<\"compatible\", \"def-compatible\", \"0\", \"compatible\">>,\n        <<\"conflict-unique-login\", \"def-unique\", \"u-d,u-e\", \"conflict\">> },\n","relation")
    need(values["stderr"],"  stderr |-> \"\",\n","stderr")
    need(values["status"],"  status |-> 0,\n","status")
    s=values["stdout"]
    sub(/^  stdout \|->\n      "/,"",s)
    sub(/",\n.*/,"",s)
    need(s,"compatible\\tdef-compatible\\t0\\tcompatible\\nconflict-unique-login\\tdef-unique\\tu-d,u-e\\tconflict\\n","raw stdout encoding")
    gsub(/\\t/,"\t",s); gsub(/\\n/,"\n",s)
    printf "%s",s > outfile
    close(outfile)
    print kind "\tlocal=" (kind=="borrowed-u-e" ? "9" : "10") "\tborrowed=" (kind=="borrowed-u-e" ? "u-e" : "none") "\tconsumed=2-roots+7-members\tstatus=0\tstdout=89"
}
