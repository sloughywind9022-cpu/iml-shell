#!/usr/bin/env python3
"""M4.3 static freeze report; no live shell, native build, installation or power actions."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import time
from xml.etree.ElementTree import ParseError

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = 1
SUITES = (
    ("m2-regression", "m2_regression.py", "python"),
    ("hardware-fixtures", "hardware_probe.test.js", "node-static"),
    ("icon-policy", "icon_policy.test.js", "node"),
    ("icon-contract", "icon_contract.py", "python"),
    ("logo-contract", "logo_contract.py", "python"),
    ("ui-primitives", "ui_primitives_contract.py", "python"),
    ("layout-policy", "layout_policy.test.js", "node"),
    ("surface-layout", "surface_layout_contract.py", "python"),
    ("system-identity", "system_identity.test.js", "node"),
    ("interaction-policy", "interaction_policy.test.js", "node"),
    ("interaction-contract", "interaction_contract.py", "python"),
    ("poll-policy", "poll_policy.test.js", "node"),
    ("profile-contract", "profile_contract.py", "python"),
    ("freeze-contract", "release_gate_contract.py", "python"),
)
# These are engineering acceptance gates, not inferred from static test results.
LIVE_GATES = (
    "fresh-qml-load-and-reload", "lifecycle-and-coexistence", "hardware-and-osd",
    "compositor-multi-monitor-hotplug", "dashboard-keyboard-and-control-hover",
    "power-confirmation-with-stub", "media-and-notifications",
    "wallpaper-native-handshake-restore-failure", "performance-baseline-comparison",
    "native-build-and-clean-vm-install-uninstall", "license-and-provenance-review",
    "clean-checkout-documentation",
)

def utc():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for data in iter(lambda:f.read(1024*1024),b""): h.update(data)
    return h.hexdigest()

def fingerprint(root):
    # Use the packaging source selection, not a recursive scan of user state.
    pkg=runpy.run_path(str(root/"scripts/iml-package.py"))
    files=set(pkg["source_files"](root))
    # Session and optional Bridge are not packaged; fingerprint only their known source.
    for rel in ("scripts/iml-session", "android-bridge/iml-bridge.py", ".gitignore"):
        p=root/rel
        if p.is_file() and not p.is_symlink(): files.add(p)
    return {str(p.relative_to(root)):sha(p) for p in sorted(files)}

def manifest_id(manifest):
    return hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(",",":")).encode()).hexdigest()

def differences(before, after):
    return sorted(k for k in set(before)|set(after) if before.get(k)!=after.get(k))

def isolated_env(tmp):
    env=dict(os.environ)
    for key in ("DISPLAY","WAYLAND_DISPLAY","HYPRLAND_INSTANCE_SIGNATURE","DBUS_SESSION_BUS_ADDRESS",
                "QS_CONFIG_PATH","IML_SHELL_DIR","NODE_OPTIONS","PYTHONPATH","PYTHONHOME","BASH_ENV","ENV"):
        env.pop(key,None)
    env.update(PYTHONDONTWRITEBYTECODE="1",HOME=str(tmp),XDG_RUNTIME_DIR=str(tmp),
               XDG_CONFIG_HOME=str(tmp/"config"),XDG_STATE_HOME=str(tmp/"state"),
               XDG_DATA_HOME=str(tmp/"data"),XDG_CACHE_HOME=str(tmp/"cache"))
    return env

def run_suite(root, suite, env):
    name,file,kind=suite
    cmd=[sys.executable if kind=="python" else "node","tests/"+file]
    if kind=="node-static": cmd.append("--static-only")
    start=time.monotonic()
    try:
        r=subprocess.run(cmd,cwd=root,env=env,capture_output=True,text=True,timeout=180)
        return dict(name=name,passed=r.returncode==0,exit_code=r.returncode,
                    stdout=r.stdout,stderr=r.stderr,seconds=round(time.monotonic()-start,3))
    except (OSError,subprocess.TimeoutExpired) as e:
        return dict(name=name,passed=False,exit_code=None,stdout="",stderr=str(e),seconds=round(time.monotonic()-start,3))

def source_blockers(root):
    blockers=[]
    if not (root/"LICENSE").is_file() or not (root/"LICENSE").stat().st_size:
        blockers.append("project LICENSE missing or empty; owner must decide licensing")
    pkg=runpy.run_path(str(root/"scripts/iml-package.py"))
    try:
        pkg["check"](root)
    except (OSError,ValueError,RuntimeError,ParseError) as e:
        blockers.append("real package source check: "+str(e))
    try:
        pkg["check_release"](root)
    except (OSError, ValueError, RuntimeError) as e:
        blockers.append("release metadata: "+str(e))
    return blockers

def verify_report(report,current):
    if report.get("schema")!=SCHEMA or report.get("kind")!="iml-static-freeze":
        raise ValueError("not a supported static freeze report")
    manifest=report.get("source_sha256")
    if not isinstance(manifest,dict) or manifest_id(manifest)!=report.get("source_id"):
        raise ValueError("invalid report fingerprint")
    if report.get("static_pass") is not True or report.get("source_stable") is not True:
        raise ValueError("report does not record a successful stable static gate")
    if [(s.get("name"),s.get("passed")) for s in report.get("results",[])] != [(s[0],True) for s in SUITES]:
        raise ValueError("report has incomplete/failed suite evidence")
    return differences(manifest,current)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    mode=ap.add_mutually_exclusive_group()
    mode.add_argument("--report",type=Path,help="Write new JSON evidence file (no overwrite)")
    mode.add_argument("--verify",type=Path,help="Compare current source with a previous successful report")
    a=ap.parse_args()
    if a.report and (a.report.exists() or a.report.is_symlink()): ap.error("report exists; choose a fresh path")
    try:
        before=fingerprint(ROOT)
        if a.verify:
            report=json.loads(a.verify.read_text())
            changed=verify_report(report,before)
            if changed:
                print("FAIL freeze fingerprint changed:",*changed,sep="\n  ")
                return 1
            print("PASS source matches static freeze:",manifest_id(before))
            print("Runtime/release approval NOT inferred from this report.")
            return 0
        with tempfile.TemporaryDirectory(prefix="iml-freeze-") as tmp:
            env=isolated_env(Path(tmp))
            results=[]
            for suite in SUITES:
                r=run_suite(ROOT,suite,env); results.append(r)
                lines=[line for line in r["stdout"].splitlines() if line.strip()]
                print(("PASS " if r["passed"] else "FAIL ")+r["name"]+(": "+lines[-1] if lines else ""),flush=True)
                if not r["passed"]: print(r["stdout"]+r["stderr"],flush=True)
        blockers=source_blockers(ROOT)
        after=fingerprint(ROOT)
        changed=differences(before,after)
        passed=sum(r["passed"] for r in results)
        ok=passed==len(results) and not changed
        report=dict(schema=SCHEMA,kind="iml-static-freeze",timestamp_utc=utc(),
                    static_pass=ok,source_stable=not changed,source_id=manifest_id(before),
                    source_sha256=before,source_changes_during_gate=changed,results=results,
                    release_ready=False,source_blockers=blockers,
                    live_gates={k:"PENDING" for k in LIVE_GATES})
        print(f"\nM4.3 static gate: {passed}/{len(results)} suites {'PASS' if ok else 'FAIL'}")
        if changed: print("FAIL source changed during tests:",*changed,sep="\n  ")
        print("Freeze fingerprint:",report["source_id"])
        for blocker in blockers: print("RELEASE BLOCKER:",blocker)
        for gate in LIVE_GATES: print("PENDING:",gate)
        print("RELEASE NOT APPROVED — static freeze candidate only.")
        if a.report:
            a.report.parent.mkdir(parents=True,exist_ok=True)
            with a.report.open("x",encoding="utf-8") as f:
                json.dump(report,f,indent=2,ensure_ascii=False); f.write("\n")
            print("Evidence report:",a.report)
        return 0 if ok else 1
    except (OSError,ValueError,RuntimeError,TypeError,KeyError) as e:
        print("FAIL freeze gate:",e,file=sys.stderr)
        return 1

if __name__=="__main__":
    raise SystemExit(main())
