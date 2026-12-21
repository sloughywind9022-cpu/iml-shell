#!/usr/bin/env python3
"""M2 static regression gate (never starts a compositor or native backend)."""
import argparse
import ast
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
SUITES = (
    ("workspace", ["node", "tests/workspace_projection.test.js"]),
    ("output", ["node", "tests/output_projection.test.js"]),
    ("events", ["node", "tests/event_sync.test.js"]),
    ("integration", ["node", "tests/compositor_regression.test.js"]),
    ("capabilities", ["node", "tests/service_capabilities.test.js"]),
    ("settings", ["node", "tests/settings_schema.test.js"]),
    ("ipc", [sys.executable, "tests/ipc_contract.py"]),
    ("packaging", [sys.executable, "tests/packaging_contract.py"]),
)

def text(value):
    return value.decode(errors="replace") if isinstance(value, bytes) else value or ""

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, help="Write evidence JSON to a new path (optional)")
    args = parser.parse_args()
    if args.report and (args.report.exists() or args.report.is_symlink()):
        parser.error("report already exists; choose a new path")
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    for key in ("IML_SHELL_DIR", "HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DISPLAY", "QS_CONFIG_PATH", "NODE_OPTIONS"):
        env.pop(key, None)
    results = []
    def record(name, passed, detail="", stdout="", stderr="", duration=0):
        results.append(dict(suite=name, passed=passed, detail=detail, stdout=stdout, stderr=stderr, seconds=round(duration,3)))
        print(("PASS" if passed else "FAIL") + " " + name + (": " + detail if detail else ""), flush=True)
        if not passed:
            print(stdout + stderr, end="" if (stdout+stderr).endswith("\n") else "\n")
    # Syntax-check source scripts only; never execute runtime lifecycle commands.
    errors=[]
    for f in sorted((ROOT/"scripts").glob("iml-*")):
        if not f.is_file(): continue
        try:
            if f.suffix == ".py": ast.parse(f.read_text(),filename=str(f))
            else:
                r=subprocess.run(["bash","-n",str(f)],capture_output=True,text=True,timeout=10,env=env)
                if r.returncode: errors.append(f.name+": "+r.stderr)
        except (OSError, SyntaxError, subprocess.TimeoutExpired) as e:
            errors.append(f.name+": "+str(e))
    record("script-syntax",not errors,"Python/Bash syntax only",stderr="\n".join(errors))
    for name,command in SUITES:
        start=time.monotonic()
        try:
            r=subprocess.run(command,cwd=ROOT,env=env,capture_output=True,text=True,timeout=120)
            lines=[line for line in r.stdout.splitlines() if line.strip()]
            record(name,r.returncode==0,lines[-1] if lines else f"exit {r.returncode}",r.stdout,r.stderr,time.monotonic()-start)
        except (OSError,subprocess.TimeoutExpired) as e:
            record(name,False,str(e),text(getattr(e,"stdout","")),text(getattr(e,"stderr","")),time.monotonic()-start)
    passed=sum(r["passed"] for r in results)
    print(f"\nM2 static gate: {passed}/{len(results)} suites {'PASS' if passed==len(results) else 'FAIL'}")
    print("DEFERRED: real QML load, native compile, Hyprland/Wayland runtime, VM/hotplug evidence")
    if args.report:
        files=[ROOT/"shell.qml",ROOT/"core/Shell.qml",ROOT/"scripts/iml-ctl"]
        files.extend(sorted((ROOT/"services/Hyprland").glob("*")))
        files.extend(ROOT/cmd[-1] for _,cmd in SUITES)
        files.append(Path(__file__).resolve())
        fingerprints={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files if p.is_file()}
        report=dict(kind="static-only",timestamp_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                    passed=passed,total=len(results),runtime="deferred",native_build="deferred",
                    contract_source_sha256=fingerprints,results=results)
        try:
            args.report.parent.mkdir(parents=True,exist_ok=True)
            with args.report.open("x",encoding="utf-8") as f:
                json.dump(report,f,ensure_ascii=False,indent=2)
                f.write("\n")
            print("Evidence report: "+str(args.report))
        except OSError as e:
            print("FAIL report: "+str(e),file=sys.stderr)
            return 1
    return 0 if passed==len(results) else 1

if __name__ == "__main__":
    raise SystemExit(main())
