# Licium

**Identity as key-value. No User table.**
Starts small like SQLite. Scales with the backend.

[日本語](README.ja.md)

An ISO standard defines identity in one sentence: "a set of attributes related to an entity."
A set of attributes is just Key:Value pairs. So I threw away the User table.

Then, before writing a single line of the implementation, I poured a very large number of AI-agent tokens into trying to break the design. Nobody normally does this for an identity store.

- **197 batches of experiments** (shell, SQLite, flat-file), up to 6 peers and 72 delivery schedules.
- **Exhaustive state search** (TLC). Every normal-case state of a small fixed scenario, 68,041 of them, was visited, and all 5 deliberately broken designs were caught.
- **Formal proof** (TLAPS). 4 modules, 8 theorems, and all 417 proof obligations machine-checked.

The most surprising thing it found:

> **A peer missing one input row returned the same answer, byte for byte, as a healthy peer.**
> It borrowed the missing row from elsewhere and arrived at the same 89 bytes. A test that looks only at output passes it. Licium stops it.

You can check it in 30 seconds. It needs only a POSIX shell and `sqlite3`, and takes under 4 seconds here.

```sh
git clone https://github.com/lef/licium && cd licium
sh model/run-reference-slice-tests.sh
# 6 reference-slice targeted tests and 25 negative identities passed
```

If you can break it, please tell me. What I want now is [counterexamples](#counterexamples-please) more than users.

> **Pre-implementation concept release.** The Rust implementation comes next. The order was code experiments first, TLA+ verification later.
> Much of the experiments, models, proofs and documents was written with LLMs (mainly Codex, also Claude). That is why the claims rest not on what an LLM says but on checks anyone can re-run.

## What is this?

A model of an identity store that holds identity as pairs, not rows or trees. Here is everything it stores:

```text
ID -> { Value, Value, Value, ... }
```

There is no User record. Put what you know about Alice in as pairs.

```text
alice -> employee-number:12345
alice -> department:security-operations
alice -> work-email:alice@example.com
alice -> public-key:key-7
alice -> manager-id:manager-42
```

No identity is stored. An identity appears when you look through a Definition.

```text
Employment Definition  ->  employee number, department, relation to manager
Login Definition       ->  work email, public key
```

Time series have stores shaped for time series. Geodata has stores shaped for geodata. Identity has always bent itself to fit rows in an RDB or a tree in LDAP. Licium does the reverse and derives the shape of the storage from the definition of identity.

In familiar terms:

| Familiar term | In Licium |
|---|---|
| a user row | ID |
| an attribute | a Key:Value pair |
| SCIM schema, claim mapping | Definition |
| replica | Head |

What it fixes is only the logical shape: pairs. Which backend holds them, and which protocol sits on top, are both kept apart from the model.

```text
protocol   OIDC, M2M, ...             replaceable
   |
 model     ID -> Values, Definition   Licium is only this
   |
backend    SQLite, flat-file, ...     replaceable
```

## What's different

**It trusts one sentence of a definition, and then tried to break it by machine before any implementation.**

### 1. The only starting point is one sentence from ISO

> a set of attributes related to an entity (ISO/IEC 24760-1)

Whether it is a person, a service or a machine, its identity is the collection of what is known about it. **A set of attributes can be written as Key:Value pairs, as it is.** This is not a clever invention. Anyone who reads the definition can see it. Licium simply takes it literally.

```text
An identity is a set of attributes
  └ a set of attributes = Key:Value pairs, so ID -> Values is stored exactly as it is
      ├ the User table becomes unnecessary
      ├ people and non-people (services, workloads, devices) all go in as the same shape
      ├ the way of looking (Definition) and the schema become ordinary data in the same store
      └ it is pairs, so it does not care which backend
```

I like distributed systems and have spent a long time looking at how different implementations model them (jj for version control, restic / rustic for backup, and others). Designing the distribution of this store with that eye, two things became clear.

```text
An Object is immutable and uniquely determined
  └ so not everyone needs to have synced everything (as in a backup repository)
      └ what is missing is known to be missing, and evaluation stops and never returns a plausible answer

Identity tolerates a delay of seconds (a token usually stays valid for minutes or hours anyway)
  └ so agreement on every write can be dropped
      ├ several Heads (the tips of writing, like the tip of a git branch) can write independently
      └ disagreement is not erased; it stays as a Conflict, and no winner is picked silently
```

<details>
<summary>Object, Root, Head (if you know git, these read almost as they are)</summary>

```text
Object   immutable data holding pairs. Once stored, it never changes
Root     a snapshot saying "these are all the Objects at this point". It points to its parent Root (a git commit)
Head     an accepted Root that is not yet anyone's parent (the tip of a git branch)

R1 <- R2 <- R3     Head A
        ^
        └-- R4     Head B
```

Because a Root points to its parent, the whole is a graph and not a single line. R3 and R4 both continue R2, and both are valid tips. Licium does not drop either one. The set of Heads (the HeadSet) is the input to evaluation, as it is.

</details>

- **Even the schema is data.** A Definition, and a Definition about Definitions, live in the same store, with no special meta hierarchy. So an evaluation can pin which Definition it looked through, and a later schema change never silently reinterprets a past result.
- **Convergence is not assumed.** While checking distribution with git and jj as references, not only multi-master but also **multi-head** without convergence came into view. Heads stay plural, and the set of Heads is the input to evaluation.
- **Pairs are the shape the cloud knows best how to scale.** DynamoDB, Bigtable and FoundationDB are key-value stores, and Spanner and CockroachDB are built on a key-value layer. Licium is a model and not an engine, so I expect the same model to grow by changing the backend (it has not yet run on a distributed key-value store).

### 2. Then I tried to break it, before any implementation

The cleaner a story is, the more it deserves suspicion. I love SQLite, and I want Licium to be something like it. SQLite earned its trust with far more [tests](https://www.sqlite.org/testing.html) than it has code. Licium is nowhere near that yet. Still, facing the same direction, I decided to try to break the design before implementing it.

One person could do this much because AI agents (mainly Codex) burned a very large number of tokens running experiments and checks over and over. This is also a record of how far design verification goes when AI is poured into it.

**First, by running things (experiments).**

- Executable experiments were stacked up as batches numbered E1 through E197. Each batch records its acceptance criteria, its results and what it does not establish. These per-batch records are not in this repository yet. They will be published in stages.
- Distribution was exercised with 6 peers, 72 schedules and adversarial delivery orders.
- Every pair and triple over 64 graphs (64² and 64³ cases) was searched for counterexamples.
- Two providers were built: one on SQLite, and an independent one on flat-file/POSIX.
- A real OIDC engine (`oidc-provider`) was connected through an adapter, and 63 suites were run. OIDC and signed machine-to-machine (M2M) authentication were carried on the same core.

**Then the design itself was checked by machine.**

- The design settled by the experiments was rewritten in mathematics (TLA+), not in code.
- The normal case of one fixed scenario (2 peers, 2 slots each, one claim) was explored exhaustively with TLC: 203,441 states generated, 68,041 distinct, with no violation of the checked invariants. A scenario with duplicates (98,369 distinct) was also exhausted.
- Five configurations with a deliberately injected defect each produced a counterexample.
- A multi-head model was also exhausted with TLC (2 peers, 4 Root branches, 3 Publication branches). When the set that arrived is the same, the evaluation is the same regardless of arrival order. This part is not proved yet.
- Proofs were written for 4 modules and 8 theorems, and TLAPS checked all 417 proof obligations. The proofs hold for behaviours of any length. But what they cover is conditional safety on a fixed small model (2 peers, 4 slots), not a generalisation over the number of peers or the size of the data.
- The proofs are not vacuous. All 8 theorems have a concrete case meeting their premises, and all 24 variants with a deliberately broken conclusion failed to prove.
- A first-time reader was given only the package and reproduced the proofs offline, in 105 seconds on Linux ARM64. The TLAPS build used then can no longer be downloaded from the same URL, because upstream replaced it.
- The conditions for reproducing were then re-examined. The proofs are unchanged, and TLAPS is run with `--stretch 4`. Without it, a run on a busy machine can fail on a time limit inside TLAPS itself. On Linux x86_64, one script starting from an empty directory closed all four proofs and rejected a copy with one false line inserted (about 5 minutes in all). That script is [`model/reproduce-tlaps.sh`](model/reproduce-tlaps.sh).
- On one Linux ARM64 machine, 158 of 160 runs closed. No run left a proof unproved. In the other 2, TLAPS itself ended abnormally, unrelated to the proofs. The cause is not known. When that happens, run it again.
- Some things are not shown yet. The TLAPS build available today is a rolling release whose contents change, so it is not known whether the next build will pass. The script cannot pin the contents, so it records the sha256 of the archive and the TLAPS version it actually ran. Other operating systems and the stable TLAPS 1.5.0 were not tried.

Proof attempts that fell short, and a batch that attacked and corrected its own evidence, were kept in the record.

<details>
<summary>What TLA+, TLC and TLAPS are</summary>

One suite of design verification tools started by Leslie Lamport: one language, and two tools that check what is written in it.

- **TLA+** is the language, for writing the design of a system in mathematics. It describes not code but which states the system can be in and how they change.
- **TLC** is the model checker. A machine visits every state the design can reach and looks for a path to something that must never happen. What it checks is a finitely bounded range.
- **TLAPS** is the proof checker. A machine checks a human-written proof step by step. It covers only the properties a proof was written for, on that model.

TLA+ is known for AWS having used it to check the designs of S3 and DynamoDB ([How Amazon Web Services Uses Formal Methods](https://cacm.acm.org/magazines/2015/4/184701-how-amazon-web-services-uses-formal-methods/fulltext)). That does not mean Licium has reached the same level of assurance as AWS.

</details>

### 3. Trying to break it found something

**The same output is not evidence of having reached it for the same reason.**

A peer missing one input row can borrow that row from elsewhere and return the same 89 bytes, byte for byte, as a healthy peer. In IdP terms, it is like a lagging replica that happens to assemble the right claims. A test that looks only at output passes it. The Licium model pins which inputs an answer was built from, so it stops this as a failure.

Other findings:

- Merging Objects closed under set union. A union of identity results does not hold in general, so the design re-evaluates after merge.
- When the same set of Heads was evaluated through two Definitions, only one produced a Conflict. A Conflict is a result of evaluation, not a storage failure.
- OIDC and M2M both arrived at the same identity information, and both pieces of evidence were kept.

## What can it do?

- **Hold any kind of identity in the same shape.** A person, an NHI (non-human identity), a workload (SPIFFE ID), a device. All of them go in as pairs.
- **Yield a different identity per purpose from the same entity.** The employment view and the login view come from the same pairs through different Definitions.
- **Let several Heads write independently.** There is no agreement on every write.
- **Swap the backend.** OIDC Authorization Code + PKCE completed on both SQLite and flat-file. The 83 black-box checks were run on SQLite (83/83).
- **Stay loosely coupled to protocols.** The Licium core does not know OIDC. A protocol sits on a replaceable adapter. SAML and other protocols should fit the same boundary, but that has not been tried yet.
- **Explain afterwards.** Pin which Roots, which Definition and which inputs were used, and the evaluation reproduces. If an input is missing, it stops and never returns a plausible answer.

The reference implementation today is not a product prototype. It confirms that the concept runs, and it stays as a comparison oracle after the Rust implementation exists.

## What has not been checked yet

Nothing is hidden. This is where feedback is most wanted.

- The proofs start from a given set of Roots. How that set is determined (computing the HeadSet, accepting a Publication) is covered only by TLC and experiments, not inside the proofs.
- TLC confirmed that when the set that arrived is the same, the evaluation does not depend on arrival order. That everything eventually reaches everyone, or convergence, is not checked yet.
- Exploration of 3 peers, 3 slots and added rows has not finished.
- The proofs are only on a fixed small model. Whether a different pin gives the same is unconfirmed.
- The proofs are about the model, not about a Rust implementation that does not exist yet.
- How to express a Conflict between Heads that never converge, and the default result under a Conflict, are undecided.
- How to express uniqueness constraints (no two people with the same email, for example) is undecided.
- Migration from LDAP, AD or SCIM has not been considered.
- There is no result on a distributed key-value store yet.

### Why I still think it will work

From here on this is expectation, not result.

**It should run on a distributed key-value store.** At its centre the model asks three things of a backend: insert an immutable Object without collision, read a pinned Root consistently, and update Current conditionally. The demand is small enough that a reference slice made of a POSIX shell and `sqlite3` passes its checks in a few seconds. Mapped on paper against Spanner's documented capabilities, they look sufficient. That is unverified on a real instance, and nothing about speed has been measured. The judge will be the same black-box checks that scored 83/83 on SQLite.

**The ground for showing Conflict is already there.** Heads standing side by side are not, by themselves, a Conflict. A Conflict is a result of evaluation, and it can be kept as ordinary data together with its grounds. What remains undecided is its representation and the default result.

## Counterexamples, please

Now, before the design is fixed in Rust, is the last cheap moment for anyone to influence it.
If you can show a case where this model breaks, please open an issue. Anything that pokes at "What has not been checked yet" above is especially welcome.

## Further reading

The repo is laid out like this. Reading from the top takes you from the concept down to the evidence.

```text
README.md        this document
docs/            things to read
model/           things to run (POSIX shell and sqlite3)
evidence/        records of what was run
```

**docs/** starts with these three.

- [Concept guide](docs/CONCEPT-GUIDE.md): the ideas, in order. Read this first.
- [Model](docs/MODEL.md): definitions of ID, Value, Definition, Root, Head and the rest.
- [Core contract](docs/CORE-CONTRACT.md): the list of what the model promises to keep.

Behind them is the support.

- [Evidence](docs/EVIDENCE.md): which experiment supports which claim, and what cannot be claimed.
- [Backend conformance](docs/BACKEND-CONFORMANCE.md) and [SQLite conformance](docs/SQLITE-CONFORMANCE.md): the checks asked of a backend, and the results on SQLite.
- [OIDC sample](docs/PROTOCOL-INTEGRATION-PROOF.md): the record of carrying a real OIDC engine.
- [Reference slice](docs/REFERENCE-SLICE.en.md): what the part you can run locally covers.

**model/** is the executable reference.

- `run-reference-slice-tests.sh`: the entry point for the 30-second check at the top.
- `reference-slice/` and `tdd/`: the reference slice itself and its tests.
- `backend-conformance-v0/`: the black-box checks for a backend.
- `protocol-integration-proof/`: the OIDC adapter and its checks.

**evidence/** holds the run results themselves (currently the SQLite reference run).

**model/tla/** is the package holding the TLA+ models, the 14 TLC configurations and the TLAPS proofs. It is placed here as it was frozen, unmodified.

- To check the TLAPS proofs yourself, run this on Linux x86_64. TLAPS is fetched from the upstream release.

  ```sh
  sh model/reproduce-tlaps.sh model/tla/successor/tlaps/proofs /tmp/licium-tlaps
  ```

- `successor/tlaps/run.sh` inside the package is a record of the procedure at the time it was frozen. It expects the TLAPS build of that time, which can no longer be downloaded, so it does not run as is today.
- The TLC run records and the record of the first-time reader's reproduction are not in this repository yet. They will be published in stages.

## What this draws on

None of this was thought up from nothing. The ideas are borrowed from the following.

- **ISO/IEC 24760-1**: the definition of identity. "A set of attributes related to an entity" was made into a model as it is.
- **[jj](https://github.com/jj-vcs/jj)** (version control): treating a conflict as first-class data and not as a failure. Allowing several unnamed heads (an idea from Mercurial).
- **[restic](https://restic.net/) / [rustic](https://rustic.cli.rs/)** (backup): a repository made of immutable data and a rebuildable index, and detecting a missing object as missing.
- **git**: seeing history as a graph of commits and branch tips.
- **[SQLite](https://www.sqlite.org/testing.html)**: starting small, and earning trust through tests.
- **TLA+ / TLC / TLAPS** (Leslie Lamport and others): checking the design itself, before any implementation.

MIT License
