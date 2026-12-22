#!/usr/bin/env python3
"""M5.3 evidence aggregation only. Never starts shell, builds, installs, signs or publishes."""
import argparse
import datetime
import json
from pathlib import Path
import re
import runpy
import sys

ROOT=Path(__file__).resolve().parents[1]
SCHEMA=1
STATUSES={"PASS","FAIL","PENDING","N/A"}

def objects(path):
    value=json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(value,dict):
        raise ValueError("Expected JSON object: "+str(path))
    return value

def write_new(path,report):
    if path.exists() or path.is_symlink(): raise ValueError("Evidence output exists; choose a new path")
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("x",encoding="utf-8") as f:
        json.dump(report,f,indent=2,ensure_ascii=False);f.write("\n")

def static_context(root,path):
    freeze=runpy.run_path(str(root/"tests/release_gate.py"))
    report=objects(path)
    changed=freeze["verify_report"](report,freeze["fingerprint"](root))
    if changed: raise ValueError("Static source changed: "+", ".join(changed[:8]))
    return freeze,report

def valid_hash(value):
    return isinstance(value,str) and re.fullmatch(r"[0-9a-f]{64}",value) is not None

def manual_template(gates,source_id,package_sha):
    if not valid_hash(source_id) or not valid_hash(package_sha):
        raise ValueError("Invalid source/package hash")
    return dict(schema=SCHEMA,kind="iml-manual-acceptance",source_id=source_id,
                package_sha256=package_sha,reviewer="",review_completed=False,
                open_blockers=[],gates={name:{"status":"PENDING","evidence":"","notes":""} for name in gates})

def manual_status(report,gates,source_id,package_sha):
    if report.get("schema")!=SCHEMA or report.get("kind")!="iml-manual-acceptance":
        raise ValueError("Invalid manual acceptance schema")
    if report.get("source_id")!=source_id or report.get("package_sha256")!=package_sha:
        raise ValueError("Manual evidence belongs to a different source/package")
    if not isinstance(report.get("gates"),dict) or set(report["gates"])!=set(gates):
        raise ValueError("Manual gate set is incomplete or unknown")
    if not isinstance(report.get("reviewer"),str) or type(report.get("review_completed")) is not bool:
        raise ValueError("Invalid reviewer metadata")
    blockers=report.get("open_blockers")
    if not isinstance(blockers,list) or any(not isinstance(x,str) or not x.strip() for x in blockers):
        raise ValueError("Invalid open_blockers list")
    result={}
    for name,entry in report["gates"].items():
        if not isinstance(entry,dict) or entry.get("status") not in STATUSES:
            raise ValueError("Invalid manual gate: "+name)
        status=entry["status"]
        for k in ("evidence","notes"):
            if not isinstance(entry.get(k),str): raise ValueError("Invalid manual field: "+name+"/"+k)
        if status in ("PASS","FAIL","N/A") and not entry["evidence"].strip():
            raise ValueError("Missing evidence reference: "+name)
        if status=="N/A" and not entry["notes"].strip():
            raise ValueError("N/A requires explicit scope/reason: "+name)
        result[name]=status
    reviewed=report["review_completed"] and bool(report["reviewer"].strip())
    if blockers or "FAIL" in result.values(): status="FAIL"
    elif not reviewed or any(x!="PASS" for x in result.values()): status="PENDING"
    else: status="PASS"
    return status,result,blockers

def vm_status(vm,reports,source_id,package_sha):
    status=vm["compare"](reports)
    if any(r.get("source_id")!=source_id or r.get("package_sha256")!=package_sha for r in reports):
        raise ValueError("VM evidence belongs to a different source/package")
    return status

def verdict(blockers,vm,manual,package_sha):
    if blockers or vm=="FAIL" or manual=="FAIL": return "BLOCKED"
    if not package_sha or vm!="PASS" or manual!="PASS": return "PENDING"
    return "READY_FOR_OWNER_REVIEW"

def build_report(root,a):
    freeze,static=static_context(root,a.static_report)
    source_id=static["source_id"]
    blockers=freeze["source_blockers"](root)
    if not isinstance(static.get("source_blockers"),list):
        raise ValueError("Static report lacks source blocker list")
    blockers=list(dict.fromkeys([*static["source_blockers"],*blockers]))
    package_sha=None
    if a.package:
        if not a.package.is_file(): raise ValueError("Package not found")
        package_sha=freeze["sha"](a.package)
    if (a.vm_reports or a.manual) and not package_sha:
        raise ValueError("Provide exact --package with runtime/manual evidence")
    vm="PENDING"; manual="PENDING"
    gates={g:"PENDING" for g in freeze["LIVE_GATES"]}
    if a.vm_reports:
        funcs=runpy.run_path(str(root/"tests/vm_acceptance.py"))
        vm=vm_status(funcs,[objects(x) for x in a.vm_reports],source_id,package_sha)
    if a.manual:
        manual,gates,open_blockers=manual_status(objects(a.manual),freeze["LIVE_GATES"],source_id,package_sha)
        blockers.extend(open_blockers)
    state=verdict(blockers,vm,manual,package_sha)
    return dict(schema=SCHEMA,kind="iml-rc-review",timestamp_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                source_id=source_id,package_sha256=package_sha,static_gate="PASS",
                vm_gate=vm,manual_gate=manual,manual_gates=gates,blockers=blockers,
                review_state=state,release_approved=False,
                limitations=["Evidence JSON is not a signature or proof of human review.",
                             "N/A stays pending until suitable evidence and support scope are reviewed.",
                             "Owner review, legal/provenance decision and explicit release action are separate."])

def main():
    p=argparse.ArgumentParser(description=__doc__)
    sub=p.add_subparsers(dest="cmd",required=True)
    d=sub.add_parser("review",help="Aggregate available evidence; default permits a draft report")
    d.add_argument("--static-report",type=Path,required=True)
    d.add_argument("--output",type=Path,required=True)
    d.add_argument("--package",type=Path)
    d.add_argument("--vm-reports",nargs=4,type=Path,metavar="JSON")
    d.add_argument("--manual",type=Path)
    d.add_argument("--require-ready",action="store_true",help="Exit 2 unless ready for owner review")
    m=sub.add_parser("manual-template",help="Create an all-PENDING checklist bound to source and package")
    for name in ("static-report","package","output"): m.add_argument("--"+name,type=Path,required=True)
    a=p.parse_args()
    try:
        if a.output.exists() or a.output.is_symlink(): raise ValueError("Evidence output exists; choose a new path")
        if a.cmd=="manual-template":
            freeze,static=static_context(ROOT,a.static_report)
            if not a.package.is_file(): raise ValueError("Package not found")
            report=manual_template(freeze["LIVE_GATES"],static["source_id"],freeze["sha"](a.package))
            write_new(a.output,report)
            print("All manual gates PENDING:",a.output)
            return 0
        report=build_report(ROOT,a)
        write_new(a.output,report)
        print("Static gate:",report["static_gate"])
        print("VM gate:",report["vm_gate"],"— manual gate:",report["manual_gate"])
        for b in report["blockers"]: print("RELEASE BLOCKER:",b)
        print("RC review:",report["review_state"],"— release approval: NO")
        print("Evidence:",a.output)
        return 2 if a.require_ready and report["review_state"]!="READY_FOR_OWNER_REVIEW" else 0
    except (OSError,ValueError,TypeError,KeyError,RuntimeError) as e:
        print("RC gate:",e,file=sys.stderr)
        return 1

if __name__=="__main__":
    raise SystemExit(main())
