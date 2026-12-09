# Licium

**Identity as key-value. No User table.**  
**A git-like identity model.**

Key:Value pairs accumulate and are never rewritten.  
Like git, each peer holds history and writes independently, and the past and the disagreements are kept as they are.  
Starts small like SQLite. Designed to scale by changing the backend.

[日本語](README.ja.md)

**In one phrase: git for identity.**
A directory service holds the current values and rewrites them. Licium accumulates pairs and assembles the state each time you look. So you can go back to the past, and disagreements do not disappear.

## What is this?

An ISO standard defines identity in one sentence: "a set of attributes related to an entity."
A set of attributes is just Key:Value pairs. So I threw away the User table. Here is everything it stores:

```text
ID -> { Value, Value, Value, ... }
```

Put what you know about Alice in as pairs.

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

Pairs are never rewritten. They accumulate, and if you know git, the way they accumulate reads almost as it is.

```text
Object   immutable data holding pairs. Once stored, it never changes
Root     a snapshot saying "these are all the Objects at this point". It points to its parent Root (a git commit)
Head     an accepted Root that is not yet anyone's parent (the tip of a git branch)

R1 <- R2 <- R3     Head A
        ^
        └-- R4     Head B
```

R3 and R4 both continue R2, and both are valid tips. Licium does not drop either one. It evaluates with both as input.

Time series have stores shaped for time series. Geodata has stores shaped for geodata. Identity has always bent itself to fit rows in an RDB or a tree in a directory. Licium does the reverse and derives the shape of the storage from the definition of identity.

## Does it hold up?

Before writing a single line of the real implementation (Rust), I poured a very large number of AI-agent tokens into trying to break the design. This is not normally done for an identity store.

- **197 batches of experiments** (shell, SQLite, flat-file), up to 6 peers and 72 delivery schedules.
- **Exhaustive state search** (TLC). For each fixed scenario, the machine visited every reachable state. The largest one (3 peers, 2 slots each) has 17,585,261 states at depth 35, with zero violations of the checked invariants. All 5 deliberately broken designs were caught.
- **Formal proof** (TLAPS). 4 modules, 8 theorems, and all 417 proof obligations machine-checked. After that, proofs for the multi-head rules and proofs that do not fix the number of peers were added.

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

> **Pre-implementation concept release.** The Rust implementation comes next (see [What comes next](#what-comes-next)). Much of the experiments, models, proofs and documents was written with LLMs (mainly Codex, also Claude), so the claims rest not on what an LLM says but on checks anyone can re-run.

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

- **Even the schema is data.** The definition of "what an employee number is" goes in as the same kind of pair as the employee number itself. So a change to a definition stays in the history, and an evaluation can pin which Definition it looked through. A later schema change never silently reinterprets a past result.
- **Convergence is not assumed.** When two sites write different things about the same person, neither overwrites the other. Both are kept side by side, and both are input when you look (multi-head).
- **Pairs are the shape the cloud knows best how to scale.** DynamoDB, Bigtable and FoundationDB are key-value stores, and Spanner and CockroachDB are built on a key-value layer. Licium is a model and not an engine, so I expect the same model to grow by changing the backend (it has not yet run on a distributed key-value store).

### 2. Then I tried to break it, before any implementation

The cleaner a story is, the more it deserves suspicion. I love SQLite, and I want Licium to be something like it. SQLite earned its trust with far more [tests](https://www.sqlite.org/testing.html) than it has code. Licium is nowhere near that yet. Still, facing the same direction, I decided to try to break the design before implementing it.

One person could do this much because AI agents (mainly Codex) burned a very large number of tokens running experiments and checks over and over. This is also a record of how far design verification goes when AI is poured into it.

**First, by running things (experiments).**

- Executable experiments were stacked up as batches numbered E1 through E197. Each batch records its acceptance criteria, its results and what it does not establish. These per-batch records are now in [`model/batches/`](model/batches/) (plans, acceptance criteria, results and audits, 158 files). This is where most of the trial and error is visible. The test scripts and fixtures of E1 through E87 are now included as well. I ran all 125 entry points in an empty copy and all 125 passed. The scripts of E88 through E197, the reviews and the work logs are here too, as the record of the work; they expect tools and a checkout that this repository does not carry. How to run E1–E87, what the records are, and what is still not included (the exchanges with Codex before publication, and the large run outputs) is in [`model/EXPERIMENTS.md`](model/EXPERIMENTS.md).
- Distribution was exercised with 6 peers, 72 schedules and adversarial delivery orders.
- Every pair and triple over 64 graphs (64² and 64³ cases) was searched for counterexamples.
- Two providers were built: one on SQLite, and an independent one on flat-file/POSIX.
- A real OIDC engine (`oidc-provider`) was connected through an adapter, and 63 suites were run. OIDC and signed machine-to-machine (M2M) authentication were carried on the same core.
- A small OIDC IdP was also built with Go and SQLite (using the ZITADEL library). Two OPs, each with its own SQLite, were given the same changes in opposite orders and returned the same subject and claims. A separately recorded trace of 16 operations was accepted by TLC, and 3 deliberately altered traces were rejected (this covers only one of the two multi-head rules). No OIDC conformance suite was run. The code is in [`toy/licium-go-idp/`](toy/licium-go-idp/).

**Then the design itself was checked by machine.**

- The design settled by the experiments was rewritten in mathematics (TLA+), not in code.
- The normal case of one fixed scenario (2 peers, 2 slots each, one claim) was explored exhaustively with TLC: 203,441 states generated, 68,041 distinct, with no violation of the checked invariants and no deadlock.
- The scenario was then widened, and each one was explored to the end with no violation. The run records are in [`model/tlc-runs/`](model/tlc-runs/).
  - the same Root arriving twice: **98,369 states**
  - the same Root arriving three times: **128,697 states**
  - one more row: **335,037 states**
  - 3 slots: **402,397 states**
  - 3 peers, 1 slot each: **382,509 states**
  - 3 peers, 2 slots each: **17,585,261 states, depth 35**
- The two 3-peer runs, however, finished by resuming from a checkpoint. In the 17,585,261-state run the JVM crashed on JDK 17 (cause unknown), and the rest was run on JDK 21. For these two, the raw output is not in the repository, only the receipts. All of this is from one machine.
- Five configurations with a deliberately injected defect each produced a counterexample.
- Proofs were written for 4 modules and 8 theorems, and TLAPS checked all 417 proof obligations. TLC fixes a scenario and counts through its states one by one. A proof covers what lies outside that: it holds however many steps a behaviour takes. What these proofs cover is conditional safety on a fixed small model (2 peers, 4 slots).
- The proofs are not vacuous. All 8 theorems have a concrete case meeting their premises, and all 24 variants with a deliberately broken conclusion failed to prove.
- A first-time reader was given only the package and reproduced the proofs offline, in 105 seconds on Linux ARM64. The records are in [`model/first-reader/`](model/first-reader/). The TLAPS build used then can no longer be downloaded from the same URL, because upstream replaced it.
- The conditions for reproducing were then re-examined. The proofs are unchanged, and TLAPS is run with `--stretch 4`. Without it, a run on a busy machine can fail on a time limit inside TLAPS itself. On Linux x86_64, one script starting from an empty directory closed all four proofs and rejected a copy with one false line inserted (about 5 minutes in all). That script is [`model/reproduce-tlaps.sh`](model/reproduce-tlaps.sh).
- On one Linux ARM64 machine, 158 of 160 runs closed. No run left a proof unproved. In the other 2, TLAPS itself ended abnormally, unrelated to the proofs. The cause is not known. When that happens, run it again.

**Before publishing, the gaps were worked on.**

- Two multi-head rules (what to do when there is more than one Head) were modelled in a fixed shape: N branches from one Base, one Merge, and one foreign Root. They were exhausted with TLC (2 peers, up to 4 Root branches and 3 Publication branches) and then proved with TLAPS (86 and 94 proof obligations). The number of peers and the number of branches may be any finite number. When the received set is the same, the evaluation is the same; receiving something again does not change the result; and a Head that was not received is never reported. All 36 variants with a premise removed or the conclusion broken failed to prove. The models and proofs are in [`model/multihead-tlaps/`](model/multihead-tlaps/). This is not a proof about DAGs of arbitrary shape.
- The agreement proofs were extended so that the number of peers and slots is not fixed (43 proof obligations for the same history, 70 for independent histories). They hold for any two peers in any finite configuration that meets the fixture conditions. What is arbitrary is the peer and slot index; the fixture rows and the command stay fixed, and three recursive definitions are treated without unfolding them.
- Whether the multi-head model connects to the agreement proofs was also examined. Having the same Heads is not enough to give the premise of the agreement proofs (the same inputs). There is a counterexample. The connection was proved only when the mapping of Root names, the row inventory and the applied claim are supplied separately (31 proof obligations).
- Whether things eventually line up (liveness) was checked with TLC. With 2 peers, a fixed set to send, and the assumption that what should be delivered is eventually delivered (weak fairness), the results eventually agree and stay agreed. Without the assumption, there are counterexamples. This is a TLC check, not a proof.
- The records for the other three are in the repository too: the proofs that do not fix the number of peers in [`model/npeer-proofs/`](model/npeer-proofs/), the bridge in [`model/multihead-bridge/`](model/multihead-bridge/), and liveness in [`model/multihead-liveness/`](model/multihead-liveness/). The two sets of proofs were run again on Linux x86_64 and the same numbers of proof obligations closed. The liveness TLC runs were not re-run.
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

In familiar terms:

| Familiar term | In Licium |
|---|---|
| a user row | ID |
| an attribute | a Key:Value pair |
| SCIM schema, claim mapping | Definition |

What it fixes is only the logical shape: pairs. Which backend holds them, and which protocol sits on top, are both kept apart from the model.

```text
protocol   OIDC, M2M, ...             replaceable
   |
 model     ID -> Values, Definition   Licium is only this
   |
backend    SQLite, flat-file, ...     replaceable
```

The reference implementation today is not a product prototype. It confirms that the concept runs, and it stays as a comparison oracle after the Rust implementation exists.

## Where is this going?

This section is not about results. It is about what kind of model this is, and where it leads.

**At the top I called this git for identity.** To be exact, the reference point is jj (Jujutsu), the generation after git. git cannot move on until a conflict is resolved. jj can hold a conflict inside the history as it is. That is what Licium follows.

Directory services stand on a view of the world that goes back to X.500. There is a tree whose shape a schema decides, and it holds the current values and rewrites them. Licium accumulates pairs and never rewrites them. A schema is made of the same pairs. Disagreement is kept, not erased. State is not something stored. It is the result of looking at certain Heads through a certain Definition. A directory service does keep a record of changes, but there is no operation that takes the state at an arbitrary past point back out of it (only partial means, such as restoring a deleted object or restoring from a backup). It is close to a shared folder with no version control and only a change log. Licium brings version control to identity. Any point in the history that is kept can be taken out. And there is no single central truth: each peer holds its own history, and peers exchange it. The smallness follows SQLite. The way data is held follows git and jj.

I expect the following to come out of that.

- **Conventions move from server internals into data.** Directory services can talk to each other because everyone shares the same protocol and a fixed schema. The Licium store does not know what `cn` is. A schema for people, a SCIM schema and an OIDC claim set all become Definitions that can be distributed and versioned. git does not know programming languages either.
- **A directory becomes one view, not the store.** From the same pairs you can lay out an LDAP-shaped tree, a relation graph and an HR roster side by side. LDAP becomes a bridge to the world so far, though not a thin one (see below).
- **Organisations become able to hold identity data together.** X.500 included a distributed directory across organisations in its design, but that never spread. In practice, synchronising directories across organisations has hardly ever worked. What worked was federation, which passes a claim at the moment of login, guest accounts created on the other side, one-way provisioning, and a one-off migration at a merger. With a store that can exchange history, a merger, a secondment or an outsourcing contract, where both sides believe they are right, can be held as Heads standing side by side, with neither overwriting the other.
- **Schema migration goes away.** Old pairs stay correct under the old Definition, and a new Definition reads both. When a schema changes later, past results are not silently reinterpreted.
- **Time becomes an ordinary operation.** "What were the permissions that day?", "why is this the value?" and "undo" are basic operations of the store, not auditing added afterwards.
- **It fits a world where writers are not only human administrators.** Agents, devices and remote sites each write, and meet later. Identity tolerates seconds of delay, so that is enough.

Something is given up in exchange: the simplicity of answering "the value is X" at once, and the comfort that everyone sees the same shape. The store carries no interoperability. Conventions of Definitions and views win it back, and that is where the design work lies from here. A protocol such as LDAP, which shows the shape of the data itself to its client, will not get away with a thin adapter the way OIDC did. I see that less as a flaw than as a difference of generation.

If pairs accumulate and are never rewritten, will this grow without bound? That question is expected, and it has been thought about. The reference point here is restic / rustic, the backup tools. Because data is immutable and uniquely determined, old history can be packed together and moved to cheap, slow storage (cold). What stays at hand is what the current evaluation needs, plus an index that can be rebuilt. When the past is needed, it is fetched from cold. Moving to cold is not discarding. What gets removed is only what was explicitly decided not to be kept from some point on. What to keep (retention) and actually removing what was decided not to be kept (prune) are designed as two sides of one decision. A request to erase personal data is handled inside that same decision. When it collides with a duty to keep records for audit, the collision is shown as a conflict, not silently settled one way. Being able to tell that an object is absent, as absent, is the footing for this. This is a design direction. It has not been built or tested.

### What comes next

What exists today is the model and a throwaway reference implementation (shell and SQLite) that checks it. The real implementation will be written in Rust, and has not been started.

1. **Now.** Publish the concept and collect counterexamples. This is the cheapest time to fix the design, before the implementation.
2. **Next.** Write the core in Rust. Rust is chosen so that types keep "a value that has passed the checks so far" from being mistaken for one that has not. The first step replaces only one part of the reference implementation with Rust and compares it against the rest using the same checks. The shell code will not be translated line by line.
3. **After that.** A backend on a distributed Key:Value store, an adapter per protocol, and directory-shaped views. Moving old history to cold storage, and retention, are built here too.

No dates are set.

## What has not been checked yet

This is where feedback is most wanted.

- The proofs in the package start from a given set of Roots. How Heads are determined is proved only for two fixed shapes, not for DAGs of arbitrary shape and not for arbitrary Definitions.
- The multi-head model and the agreement proofs are connected only conditionally. Having the same Heads is not enough. That one correctly realises the other (a refinement) is not shown.
- That everything eventually reaches everyone and lines up was only checked with TLC, with 2 peers and under weak fairness. It is not proved. Nor is it a guarantee that a network delivers.
- The TLC results are per fixed scenario. Nothing larger than 3 peers with 2 slots each has been exhausted.
- A pin (the specification that fixes which inputs an evaluation uses) is fixed as a label inside the model. Whether a request for a different pin gives the same is unconfirmed.
- The proofs are about the model, not about a Rust implementation that does not exist yet. The correspondence between model and implementation is not shown.
- How to express a Conflict between Heads that never converge, and the default result under a Conflict, are undecided.
- How to express uniqueness constraints (no two people with the same email, for example) is undecided.
- Migration from LDAP, AD or SCIM has not been considered.
- There is no result on a distributed key-value store yet.

### Why I still think it will work

From here on this is expectation, not result.

**It should run on a distributed key-value store.** At its centre the model asks three things of a backend: insert an immutable Object without collision, read a pinned Root consistently, and update Current (the marker that points at the present tips) conditionally. The demand is small enough that a reference slice made of a POSIX shell and `sqlite3` passes its checks in a few seconds. Mapped on paper against Spanner's documented capabilities, they look sufficient. That is unverified on a real instance, and nothing about speed has been measured. The judge will be the same black-box checks that scored 83/83 on SQLite.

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

**model/tlc-runs/** holds the TLC run records: the configurations, outputs and receipts for seven scenarios.

**model/multihead-tlaps/** holds the models and proofs for the two multi-head rules.

**model/batches/** holds the per-batch records from E1 through E197.

**model/EXPERIMENTS.md** explains how to run the experiments of E1 through E87, and lists the scripts of E88 through E197 and the working records (`model/reviews/`, `model/worklogs/`, and the TLC outputs before publication). The scripts and fixtures are directly under `model/` and in `model/experiments/`, `model/tdd/`, `model/six-peer-conflict/`, `model/filesystem-sync-contract/` and a few smaller directories.

**toy/licium-go-idp/** is the small OIDC IdP built with Go and SQLite. It is a verification toy, not something to use in production.

**model/npeer-proofs/** holds the records of the agreement proofs that do not fix the number of peers.

**model/multihead-bridge/** holds the records of the conditional bridge between the multi-head model and the agreement proofs.

**model/multihead-liveness/** holds the records of the TLC liveness checks.

**model/first-reader/** holds the records of the first-time reader's reproductions, including the first one, which did not fully succeed.

These four are copied as they were in the working repository. Links in them that point outside their own directory do not resolve here.

## What this draws on

None of this was thought up from nothing. The ideas are borrowed from the following.

- **ISO/IEC 24760-1**: the definition of identity. "A set of attributes related to an entity" was made into a model as it is.
- **[jj](https://github.com/jj-vcs/jj)** (version control): treating a conflict as first-class data and not as a failure. Allowing several unnamed heads (an idea from Mercurial).
- **[restic](https://restic.net/) / [rustic](https://rustic.cli.rs/)** (backup): a repository made of immutable data and a rebuildable index, and detecting a missing object as missing.
- **git**: seeing history as a graph of commits and branch tips.
- **[SQLite](https://www.sqlite.org/testing.html)**: starting small, and earning trust through tests.
- **TLA+ / TLC / TLAPS** (Leslie Lamport and others): checking the design itself, before any implementation.

MIT License
