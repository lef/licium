"""Build two isolated import roots (recursive concrete P4 vs proof P4).
No source rewriting in either upstream lane. Run from repository root.
"""
from pathlib import Path
import shutil
import re

d=Path(__file__).resolve().parent
a=d.parents[1]/"prepublic-multihead-tlaps"
p4=d.parent/"source/p4/proofs"
pc=d.parents[1]/"prepublic-p4-wider/cases/N"
t=d/"tlc"
p=d/"proof"
t.mkdir(exist_ok=True)
p.mkdir(exist_ok=True)
for source in pc.glob("*.tla"): shutil.copyfile(source,t/source.name)
for dest in (p,t):
    shutil.copyfile(a/"Versions.tla",dest/"Versions.tla")
shutil.copyfile(a/"VersionsProof.tla",p/"VersionsProof.tla")
shutil.copyfile(p4/"P4Inputs.tla",p/"P4Inputs.tla")
# Copy the actual P4 predicate rather than introducing a lookalike "agreement".
# It only refers to these two attempt records, not to P4 state variables.
orig=(p4/"P4Agreement.tla").read_text()
eq=orig[orig.index("EqualInputs(a,b) =="):orig.index("Agree(a,b) ==")]
(p/"AgreementInterface.tla").write_text("---- MODULE AgreementInterface ----\n"+eq+"====\n")
shutil.copyfile(p/"AgreementInterface.tla",t/"AgreementInterface.tla")
adapter=(d/"adapter.inc").read_text()
for path in [p/"BridgeProof.tla",t/"Connected.tla"]:
    template=(d/(path.stem+".in")).read_text()
    path.write_text(template.replace("(* ADAPTER *)",adapter))
