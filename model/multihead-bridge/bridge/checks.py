"""Serial D bounded controls; no cache sharing and no source edited in place."""
import shutil
import subprocess as sp
import sys
import tempfile
from pathlib import Path

d=Path(__file__).resolve().parent.relative_to(Path.cwd().resolve())
a=d.parents[1]/"prepublic-multihead-tlaps"
out=Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=False)
def do(name,kind,source,mod,expected,mutate):
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        p=Path(tmp).resolve().relative_to(Path.cwd().resolve())
        for f in source.glob("*.tla"): shutil.copyfile(f,p/f.name)
        cfg=p/"case.cfg"
        cfg.write_text((d/"connected.cfg").read_text())
        mutate(p,cfg)
        cmd=[sys.executable,str(a/"run.py"),kind,mod,str(p),str(out/name),"120"]
        if kind=="tlc": cmd.append(str(cfg))
        rc=sp.run(cmd).returncode
        print(name,rc,expected,sep="\t",flush=True)
        return rc==expected


good=[]
for title,goal,by in (
   ("mapped-no-cut",r"Spec => [](\A p,q \in Peers : Encoded(result[p]) = Encoded(result[q]))","MappedState, SameCuts"),
   ("mapped-false","Spec => []FALSE","MappedState, SameCuts"),
   ("mapped-strong",r"Spec => [](Mapped /\ (\A p \in Peers : Admitted(result[p])))","MappedState, SameCuts"),
   ("joint-no-inventory",r"Spec => []ChangedJoint","JoinedState, SameCuts"),
   ("joint-false","Spec => []FALSE","JoinedState, SameCuts"),
   ("joint-strong",r"Spec => []ChangedJoint","JoinedState, SameCuts")):
    def generate(p,cfg):
        old=(p/"BridgeProof.tla").read_text()
        definition=old[old.index("Joint =="):old.index("LEMMA MappedState")].replace("Joint ==","ChangedJoint ==")
        if title=="joint-no-inventory": definition=definition.replace(r" /\ l=k","")
        if title=="joint-strong": definition+=r"      /\ Wrap(result[p],s,l,c) = Wrap(result[q],t,k,z)"+"\n"
        # The unchanged theorem's proof step cannot discharge these targets.
        (p/"Control.tla").write_text("---- MODULE Control ----\nEXTENDS BridgeProof\n"+definition+
                                     f"THEOREM Changed == {goal}\n  BY {by}, PTL\n====\n")
    good.append(do(title,"proof",d/"proof","Control",10,generate))

for prop in ("NoEarly","NoDifferentInventory","NoDone"):
    def witness(p,cfg):
        cfg.write_text(cfg.read_text()+f"INVARIANT {prop}\n")
    good.append(do(prop,"tlc",d/"tlc","Connected",12,witness))

def swap(p,cfg):
    f=p/"Connected.tla"; text=f.read_text()
    old='THEN <<"r-d","r-e">> ELSE <<"r-d">>'
    assert text.count(old)==1
    f.write_text(text.replace(old,'THEN <<"r-e","r-d">> ELSE <<"r-d">>'))
good.append(do("wrong-order","tlc",d/"tlc","Connected",11,swap))
sys.exit(0 if all(good) else 1)
