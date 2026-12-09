BEGIN { generated = distinct = queue = depth = frame = "NA" }
{
    line = $0
    gsub(/,/, "", line)
    if (line ~ /^Progress\([0-9]+\).* states generated .* distinct states found .* states left on queue\.$/) {
        depth = line
        sub(/^Progress\(/, "", depth)
        sub(/\).*/, "", depth)
        sub(/^Progress\([0-9]+\).*: /, "", line)
        sub(/ \([^)]*\)/, "", line)
        sub(/ \([^)]*\)/, "", line)
        if (split(line, f, " ") == 12) {
            generated = f[1]; distinct = f[4]; queue = f[8]; frame = "progress"
        } else {
            depth = "NA"
        }
    } else if (line ~ /^[0-9]+ states generated [0-9]+ distinct states found [0-9]+ states left on queue\.$/) {
        split(line, f, " ")
        generated = f[1]; distinct = f[4]; queue = f[8]; frame = "final"; depth = "NA"
    } else if (line ~ /^The depth of the complete state graph search is [0-9]+\.$/ && frame == "final") {
        split(line, f, " ")
        depth = f[10]
        sub(/\.$/, "", depth)
    }
}
END {
    print "generated\tdistinct\tqueue\tdepth\tobserved_line"
    print generated "\t" distinct "\t" queue "\t" depth "\t" frame
}
