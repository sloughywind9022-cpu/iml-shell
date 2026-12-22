#!/usr/bin/env python3
"""Pure fixtures for the VM evidence collector (no pacman or compositor commands)."""
from pathlib import Path
import runpy
import tempfile
import time
root=Path(__file__).resolve().parents[1]
g=runpy.run_path(str(root/"tests/vm_acceptance.py"))
def rejects(fn):
    try: fn()
    except ValueError: return
    raise AssertionError("expected rejection")
names={"usr/bin/iml-ctl","usr/share/iml-shell/shell.qml"}
good=[".PKGINFO",".BUILDINFO",".MTREE","usr/","usr/bin/","usr/bin/iml-ctl","usr/share/iml-shell/shell.qml"]
assert g["audit_names"](good,names)==2
for bad in [good+[".INSTALL"],good+["usr/bin/hyprpaper"],good+["../outside"],good+["/etc/passwd"],good+["usr/bin/iml-ctl"],good[:-1]]:
    rejects(lambda:g["audit_names"](bad,names))
with tempfile.TemporaryDirectory() as d:
    p=Path(d); src=p/"src";src.write_text("test")
    stage=p/"stage";(stage/"usr/share/iml-shell").mkdir(parents=True)
    f=stage/"usr/share/iml-shell/shell.qml";f.write_text("test");f.chmod(0o644)
    (stage/"usr/bin").mkdir();link=stage/"usr/bin/iml-ctl";link.symlink_to("../share/iml-shell/scripts/iml-ctl")
    (stage/"usr/lib/iml-shell").mkdir(parents=True);elf=stage/"usr/lib/iml-shell/iml-hyprpaper";elf.write_bytes(b"\x7fELFfixture");elf.chmod(0o755)
    args=(stage,{"usr/share/iml-shell/shell.qml":src},{"usr/bin/iml-ctl":"../share/iml-shell/scripts/iml-ctl"},{"usr/lib/iml-shell/iml-hyprpaper"})
    assert not g["installed_errors"](*args)
    f.write_text("tamper");assert g["installed_errors"](*args)
    f.write_text("test");link.unlink();link.symlink_to("/usr/bin/qs");assert g["installed_errors"](*args)
    log=p/"test.log";log.write_text("INFO: Configuration Loaded\n")
    assert g["log_status"](log,time.time())[0]=="PASS"
    assert g["log_status"](log,time.time()+4000)[0]=="PENDING"
    log.write_text("INFO: Configuration Loaded\nFailed to load configuration\n")
    assert g["log_status"](log,time.time())[0]=="FAIL"
    report=p/"report.json";g["emit"]({"fixture":True},report);rejects(lambda:g["emit"]({},report))
reports=[]
for phase in g["PHASES"]:
    ns={"vm-detected","package-identity","archive-paths","package-state","user-data-sentinel"}
    ns|={"package-version","pacman-integrity","installed-content"} if phase in ("installed","runtime") else {"owned-paths-absent"}
    if phase=="runtime": ns|={"hyprland-session","single-packaged-iml","ipc-capabilities","ipc-syncStatus","private-wallpaper-socket","fresh-load-log"}
    reports.append(dict(schema=1,kind="iml-vm-phase",phase=phase,source_id="source",package_sha256="pkg",
                        stock_hyprpaper_sha256="stock",sentinel_sha256="data",automated_status="PASS",
                        checks=[dict(name=n,status="PASS") for n in sorted(ns)]))
assert g["compare"](reports)=="PASS"
rejects(lambda:g["compare"](reports[::-1]))
for key in ("source_id","package_sha256","sentinel_sha256","stock_hyprpaper_sha256","automated_status","checks"):
    altered=[*reports[:3],dict(reports[3],**{key:"changed" if key!="checks" else []})]
    rejects(lambda:g["compare"](altered))
reports[2]["automated_status"]="PENDING";reports[2]["checks"][0]["status"]="PENDING"
assert g["compare"](reports)=="PENDING"
print("PASS: archive traversal/hooks/stock paths, installed content, log freshness, evidence no-overwrite, phase mismatch and pending handling (fixtures only)")
