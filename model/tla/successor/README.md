# Licium: recheck the P4 proofs / P4の証明を最初から検査する

This private proof-only candidate checks four targets. It is not the earlier
14-configuration TLC search. Start in the directory containing this README on
Linux ARM64 with a writable fresh output directory (here `/out`). The base OS
needs POSIX shell, curl with CA certificates, GNU coreutils, diff, tar and gzip.

1. Check the package. From here, run `sha256sum -c SHA256SUMS`.
2. With network access, run `sh setup.sh tlaps-successor /out/proof-tools`.
   This downloads the pinned upstream archive (about 57 MiB) and checks its
   digest before extraction. A changed archive is a failure, not a reason to
   replace the checksum.
3. No network is needed now. Run
   `TLAPM=/out/proof-tools/tlaps/bin/tlapm sh tlaps/run.sh /out/proof successor`.
   Do not skip the prerequisite. Inspect `/out/proof/results.tsv` and the
   per-target stdout, stderr and exit status. If a step fails, retain its
   output; do not rerun it into the same directory.

The subjects are P4LocalSuccess, P4Agreement, P4IndependentHistories and
P4EffectiveCut. These are theorems about a fixed model with a documented
three-operator abstraction, not about all identity systems or an implementation.
