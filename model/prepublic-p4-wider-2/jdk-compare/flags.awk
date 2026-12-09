# Validate PrintFlagsFinal without retaining the VM's other settings.
BEGIN {
    want["UseParallelGC"]="true"; want["UseSerialGC"]="false"
    want["MaxHeapSize"]="805306368"; want["InitialHeapSize"]="33554432"
    want["ThreadStackSize"]="4096"; want["ReservedCodeCacheSize"]="67108864"
    want["MaxMetaspaceSize"]="134217728"; want["ActiveProcessorCount"]="1"
    want["UseCompressedOops"]="false"; want["UseCompressedClassPointers"]="false"
    want["ExitOnOutOfMemoryError"]="true"
}
($2 in want) && ($3=="=" || $3==":=") {
    if ($4==want[$2]) {seen[$2]=1; print $2,want[$2]}
    else {bad=1; print $2,"unexpected-effective-value"}
}
END {for (flag in want) if (!seen[flag]) {bad=1;print flag,"unconfirmed"};exit bad}
