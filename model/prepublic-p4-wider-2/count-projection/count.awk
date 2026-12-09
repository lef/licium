# Arithmetic on small receipt masks. No TLC logs, counts or TLA modules are inputs.
# Root=1, member=2, optional unselected row=4; all initial local rows implicit.
function subset(a,b) {
    while (a) {
        if (a%2 > b%2) return 0
        a=int(a/2); b=int(b/2)
    }
    return 1
}
# Number of slot-record suffixes after Issue for a fixed current inventory m.
# Floor is the Resolve mask captured by the preceding terminal slot.
function suffix(n,floor_mask,m,    total,o,r) {
    if (!n) return 1
    total=1  # all still unused
    for (o=0;o<=m;o++) if (subset(floor_mask,o) && subset(o,m)) {
        total+=2  # open or applied: both remember the exact Open mask
        for (r=0;r<=m;r++) if (subset(o,r) && subset(r,m)) {
            if (subset(3,r)) total++   # ready, not yet sealed
            # Exactly one terminal form per Resolve mask: failed, or done after Use.
            total+=suffix(n-1,r,m)
        }
    }
    return total
}
function local_count(top,slots,dup,issued,    sum,m,o,w,forms) {
    sum=0
    for (m=0;m<=top;m++) {
        w=subset(1,m) ? dup+1 : 1
        if (issued) forms=suffix(slots,0,m)
        else {
            forms=1   # no Apply possible, only the first slot may be open
            for (o=0;o<=m;o++) if (subset(o,m)) forms++
        }
        sum+=w*forms
    }
    return sum
}
function family(label,npeers,slots,dlimit,noiseE,    g,i,j,product,x,before,after) {
    for (g=0;g<=1;g++) {
        product=1
        for (i=1;i<=npeers;i++) {
            x=local_count(i==2 && noiseE ? 7 : 3,slots,i==1 ? dlimit : 1,g)
            product*=x
        }
        if (g) after=product; else before=product
    }
    printf "%s\t%.0f\t%.0f\t%.0f\n", label,before,after,before+after
}
BEGIN {
    print "fixture\tbefore_issue\tafter_issue\tdistinct_prediction"
    family("N",2,2,1,0)
    family("Dup2",2,2,2,0)
    family("Dup3",2,2,3,0)
    family("Row3",2,2,1,1)
    family("Peer3",3,2,1,0)
    family("Slot3",2,3,1,0)
}
