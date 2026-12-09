"""Mutate the original property in place in a *new* snapshot, never in the
running tree. In particular the original inductive-state proof sees the
changed definition itself (no new opaque temporal atom).
"""
from pathlib import Path
import shutil
import tempfile
import subprocess as sp
import sys

d=Path(__file__).resolve().parent.relative_to(Path.cwd().resolve())
runner=d.parents[1]/"prepublic-multihead-tlaps/run.py"
out=Path(sys.argv[1]); out.mkdir(parents=True,exist_ok=False)
changes=[
    ("mapped-no-cut",r"inbox[p] = inbox[q] => Encoded(result[p])","Encoded(result[p])"),
    ("mapped-false","== Spec => []Mapped","== Spec => []FALSE"),
    ("mapped-strong","== Spec => []Mapped",r"== Spec => [](Mapped /\ (\A p \in Peers : Admitted(result[p])))"),
    ("joint-no-inventory",r"Admitted(result[p]) /\ l=k /\ c=z",r"Admitted(result[p]) /\ c=z"),
    ("joint-false","== Spec => []Joint","== Spec => []FALSE"),
    ("joint-strong",r"/\ EqualInputs(Wrap(result[p],s,l,c),Wrap(result[q],t,k,z))",
     r"/\ EqualInputs(Wrap(result[p],s,l,c),Wrap(result[q],t,k,z))"+"\n"+
     r"      /\ Wrap(result[p],s,l,c) = Wrap(result[q],t,k,z)"),
]
for name,old,new in changes:
    with tempfile.TemporaryDirectory(dir=out) as temp:
        p=Path(temp).resolve().relative_to(Path.cwd().resolve())
        for file in (d/"proof").glob("*.tla"): shutil.copyfile(file,p/file.name)
        f=p/"BridgeProof.tla"; text=f.read_text(); assert text.count(old)==1
        f.write_text(text.replace(old,new))
        rc=sp.run([sys.executable,str(runner),"proof","BridgeProof",str(p),str(out/name),"120"]).returncode
        print(name,rc,flush=True)
        if rc!=10: sys.exit(1)
