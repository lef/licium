# TLC run records

Raw records of the TLC runs that the top-level README cites. Each scene is a
finite, fixed configuration. TLC visited every reachable state of that
configuration and reported no violation of the checked invariants and no
deadlock.

| Scene | What is fixed | Distinct states | Depth | Record |
|---|---|---:|---:|---|
| N | 2 peers, 2 slots each, normal case | 68,041 | 24 | [`runs/N/stdout`](runs/N/stdout) |
| Dup2 | N, same Root may arrive twice | 98,369 | 25 | [`runs/Dup2/stdout`](runs/Dup2/stdout) |
| Dup3 | N, same Root may arrive three times | 128,697 | 26 | [`runs/Dup3/stdout`](runs/Dup3/stdout) |
| Row3 | N with one more row | 335,037 | 25 | [`runs/Row3/stdout`](runs/Row3/stdout) |
| Slot3 | 2 peers, 3 slots each | 402,397 | 32 | [`runs/Slot3/stdout`](runs/Slot3/stdout) |
| N3 | 3 peers, 1 slot each | 382,509 | 23 | [`receipts/N3-RECEIPT.md`](receipts/N3-RECEIPT.md) |
| Peer3 | 3 peers, 2 slots each | 17,585,261 | 35 | [`receipts/Peer3-C1-RECEIPT.md`](receipts/Peer3-C1-RECEIPT.md) |

`cases/<scene>/` holds the TLA+ modules and the `.cfg` that each run read.
`runs/<scene>/` holds TLC's standard output and exit code as captured.

## What these records are, and are not

- For N, Dup2, Dup3, Row3 and Slot3, the raw TLC output is here.
- For N3 and Peer3, only the receipt is here. The raw output stayed on the
  machine that ran them and is not in this repository. The receipts give its
  size and SHA-256. They also mention helper scripts and paths that are not
  published.
- Both N3 and Peer3 finished from a TLC checkpoint, not from a cold start.
  Peer3 was started on JDK 17, which crashed (SIGSEGV in the JVM), and was
  completed on JDK 21 with the C2 compiler disabled. The cause of the crash is
  not known. It is a mixed-JVM continuation.
- TLC stores fingerprints of states, not the states themselves. For Peer3 it
  estimated the chance of a fingerprint collision at 2.7E-5.
- Every scene is finite. None of these runs says anything about an arbitrary
  number of peers, and none of them is a proof.
- The runs were made on one machine (Linux aarch64 under WSL2). They have not
  been repeated elsewhere.
