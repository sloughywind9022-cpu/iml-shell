#!/usr/bin/env python3
"""M5.3 evidence-state fixtures; no live or publish operations."""
from pathlib import Path
import copy
import runpy
import re
import tempfile
root=Path(__file__).resolve().parents[1]
g=runpy.run_path(str(root/"tests/rc_gate.py"))
def rejects(fn):
    try: fn()
    except ValueError: return
    raise AssertionError("Expected rejection")
gates=("hardware","wallpaper")
source="a"*64; pkg="b"*64
m=g["manual_template"](gates,source,pkg)
assert g["manual_status"](m,gates,source,pkg)[0]=="PENDING"
for x in m["gates"].values(): x.update(status="PASS",evidence="fixture log")
assert g["manual_status"](m,gates,source,pkg)[0]=="PENDING"
m.update(reviewer="fixture reviewer",review_completed=True)
assert g["manual_status"](m,gates,source,pkg)[0]=="PASS"
rejects(lambda:g["manual_status"](m,gates,source,"c"*64))
for patch in ({"gates":{}},{"review_completed":"yes"},{"open_blockers":[""]},{"schema":2}):
    rejects(lambda:g["manual_status"](dict(m,**patch),gates,source,pkg))
bad=copy.deepcopy(m);bad["gates"]["hardware"]["evidence"]=""
rejects(lambda:g["manual_status"](bad,gates,source,pkg))
bad=copy.deepcopy(m);bad["gates"]["hardware"].update(status="N/A",notes="no device")
assert g["manual_status"](bad,gates,source,pkg)[0]=="PENDING"
bad["gates"]["hardware"].update(status="FAIL")
assert g["manual_status"](bad,gates,source,pkg)[0]=="FAIL"
assert g["manual_status"](dict(m,open_blockers=["critical bug"]),gates,source,pkg)[0]=="FAIL"
vm={"compare":lambda r:"PASS"}
assert g["vm_status"](vm,[dict(source_id=source,package_sha256=pkg)],source,pkg)=="PASS"
rejects(lambda:g["vm_status"](vm,[dict(source_id="other",package_sha256=pkg)],source,pkg))
for blockers in ([],["LICENSE"]):
    for v in ("FAIL","PENDING","PASS"):
        for manual in ("FAIL","PENDING","PASS"):
            for artifact in (None,pkg):
                expect="BLOCKED" if blockers or v=="FAIL" or manual=="FAIL" else "READY_FOR_OWNER_REVIEW" if artifact and v==manual=="PASS" else "PENDING"
                assert g["verdict"](blockers,v,manual,artifact)==expect
with tempfile.TemporaryDirectory() as t:
    p=Path(t)/"report.json";g["write_new"](p,m);rejects(lambda:g["write_new"](p,{}))
for name in ("major-update-guide.md","major-update-install.md","major-update-architecture.md",
             "major-update-release-notes.md","release-candidate.md"):
    text=(root/"docs"/name).read_text()
    for link in re.findall(r"\[[^\]]+\]\(([^)]+\.md)\)",text):
        assert (root/"docs"/link).is_file(), (name,link)
assert "~/Pictures/Wallpapers" in (root/"docs/major-update-install.md").read_text()
print("PASS: RC evidence binding, missing/manual/failed/N/A gates, blocker matrix, owner review, no overwrite and documentation links")
