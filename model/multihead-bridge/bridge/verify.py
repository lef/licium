"""Check both upstream bindings, every stream digest, and actual target outcomes."""
from pathlib import Path
import csv
import gzip
import hashlib
import re
import tarfile

d=Path(__file__).resolve().parent
a=d.parents[1]/"prepublic-multihead-tlaps"
art=d.parents[2]/"publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz"
def same(path,other): assert path.read_bytes()==other.read_bytes(),path
def snapshot(path,other): assert gzip.decompress(path.read_bytes())==other.read_bytes(),path
def row(p): return list(csv.DictReader((p/"receipt.tsv").read_text().splitlines(),delimiter="\t"))[0]
def check(p,rc,pattern,stream):
    assert row(p)["exit"]==str(rc) and pattern in (p/stream).read_text(),p

assert hashlib.sha256(art.read_bytes()).hexdigest()=="dfb1bc803382e29d89d16981b787388207933301dc4e40b3107e58c9f40f768b"
with tarfile.open(art) as tf:
    for f in (d/"tlc").glob("P4*.tla"): assert f.read_bytes()==tf.extractfile("./tlc/"+f.name).read()
    for f in (d.parent/"source/p4/proofs").glob("*.tla"):
        assert f.read_bytes()==tf.extractfile("./successor/tlaps/proofs/"+f.name).read()
    orig=tf.extractfile("./successor/tlaps/proofs/P4Agreement.tla").read()
    predicate=orig[orig.index(b"EqualInputs(a,b) =="):orig.index(b"Agree(a,b) ==")]
    assert (d/"proof/AgreementInterface.tla").read_bytes()==b"---- MODULE AgreementInterface ----\n"+predicate+b"====\n"
for tree in ("tlc","proof"):
    same(d/tree/"Versions.tla",a/"Versions.tla")
    snapshot(d/"runs"/("connected-03" if tree=="tlc" else "proof-03")/"Versions.tla.gz",a/"Versions.tla")
same(d/"proof/VersionsProof.tla",a/"VersionsProof.tla")
snapshot(d/"runs/proof-03/VersionsProof.tla.gz",a/"VersionsProof.tla")
same(d/"proof/P4Inputs.tla",d.parent/"source/p4/proofs/P4Inputs.tla")
for f in (d/"runs").rglob("receipt.tsv"):
    p=f.parent
    for stream in ("stdout","stderr"):
        assert hashlib.sha256((p/stream).read_bytes()).hexdigest()==row(p)[stream+"_sha256"],p
rh=d/"runs"
check(rh/"proof-03",0,"All 31 obligations proved.","stderr")
snapshot(rh/"proof-03/BridgeProof.tla.gz",d/"proof/BridgeProof.tla")
snapshot(rh/"connected-03/Connected.tla.gz",d/"tlc/Connected.tla")
check(rh/"connected-03",0,"Model checking completed. No error has been found.","stdout")
check(rh/"connected-03",0,"27 states generated, 26 distinct states found, 0 states left on queue.","stdout")
for name,depth in (("NoEarly",3),("NoDifferentInventory",5),("NoDone",26)):
    p=rh/"controls"/name
    check(p,12,"Invariant "+name+" is violated.","stdout")
    check(p,12,f"The depth of the complete state graph search is {depth}.","stdout")
check(rh/"controls/wrong-order",11,"Deadlock reached.","stdout")
for name in ("mapped-no-cut","mapped-false","mapped-strong","joint-no-inventory","joint-false","joint-strong"):
    check(rh/"controls"/name,10,"1/4 obligations failed.","stderr")
    p=rh/"full-controls"/name
    check(p,10,"1/31 obligations failed.","stderr")
    target={"mapped-no-cut":46,"mapped-false":48,"mapped-strong":48,
            "joint-no-inventory":50,"joint-false":52,"joint-strong":51}[name]
    assert re.search(rf'File "\./BridgeProof.tla", line {target}, [^\n]+\n\[ERROR\]: Could not prove', (p/"stderr").read_text())
print("source, streams, healthy proofs/TLC, witnesses, mutants: OK")
