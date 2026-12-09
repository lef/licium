# Retain and inspect the actual last TLC state, not a case-name-only marker.
# The full raw log remains authoritative; this checks the required finite witness.
/^State [0-9]+:/ {last=$0 "\n"; in_state=1; count++; next}
/^[0-9]+ states generated/ {in_state=0}
/^The depth of/ {in_state=0}
/^Finished in/ {in_state=0}
in_state {last=last $0 "\n"}
END {
    printf "%s", last > state_file
    compact=last
    gsub(/[[:space:]]/, "", compact)
    ok=(count>1)
    if (case_name=="mutant-latest") {
        ok=ok && index(compact,"phase=\"done\"") && index(compact,"reqRoot=\"R0\"") \
           && index(compact,"usedRoot=\"R1\"") \
           && index(compact,"view={<<\"subject-x\",\"Alicia\">>}")
    } else if (case_name=="mutant-checked") {
        ok=ok && index(compact,"phase=\"done\"") && index(compact,"checkPassed=TRUE") \
           && index(compact,"useCap=FALSE")
    } else if (case_name=="witness-old-head") {
        ok=ok && index(compact,"phase=\"done\"") && index(compact,"reqRoot=\"R0\"") \
           && index(compact,"usedRoot=\"R0\"") && index(compact,"checkHead=\"R0\"") \
           && index(compact,"useHead=\"R1\"") \
           && index(compact,"view={<<\"subject-x\",\"Alice\">>}")
    } else if (case_name=="witness-capability-failure") {
        ok=ok && index(compact,"phase=\"failed\"") && index(compact,"checkPassed=TRUE") \
           && index(compact,"useCap=FALSE") && index(compact,"reason=\"CAPABILITY_MISSING\"") \
           && index(compact,"view={}") && index(compact,"provenance={}")
    } else ok=0
    if (!ok) {print "CONCRETE_TRACE_MISMATCH"; exit 1}
    printf "CONCRETE_TRACE_MATCH\t%s\tstates=%d\n", case_name, count
}
