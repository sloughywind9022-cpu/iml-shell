#!/usr/bin/env python3
"""M5.2 read-only evidence collector. Never installs, uninstalls, signals or launches ImL."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import runpy
import shutil
import stat
import subprocess
import sys
import time

ROOT=Path(__file__).resolve().parents[1]
INSTALLED=Path("/usr/share/iml-shell")
PHASES=("preinstall","installed","runtime","removed")
META={".PKGINFO",".BUILDINFO",".MTREE"}

def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for b in iter(lambda:f.read(1024*1024),b""): h.update(b)
    return h.hexdigest()

def run(*args):
    try:
        return subprocess.run(list(args),capture_output=True,text=True,timeout=20,
                              env=dict(os.environ,LC_ALL="C"))
    except (OSError,subprocess.TimeoutExpired):
        return None

def expected(root):
    p=runpy.run_path(str(root/"scripts/iml-package.py"))
    files={str(Path("usr/share/iml-shell")/x.relative_to(root)):x for x in p["runtime_files"](root)}
    licenses=Path("usr/share/licenses/iml-shell")
    for name,rel in [("hyprpaper-LICENSE",p["DAEMON"]/"LICENSE"),
                     ("hyprpaper_core.xml",p["IPC"]/"protocol/hyprpaper_core.xml"),
                     ("wlr-layer-shell-unstable-v1.xml",p["DAEMON"]/"protocols/wlr-layer-shell-unstable-v1.xml"),
                     ("ImL-LICENSE",Path("LICENSE")),("third-party-notices.md",Path("docs/third-party-notices.md"))]:
        if (root/rel).is_file(): files[str(licenses/name)]=root/rel
        elif name in ("hyprpaper-LICENSE","hyprpaper_core.xml","wlr-layer-shell-unstable-v1.xml"):
            raise ValueError("Missing expected native source notice: "+str(rel))
    links={"usr/bin/"+n:"../share/iml-shell/scripts/"+n for n in p["CLI"]}
    binaries={"usr/lib/iml-shell/iml-hyprpaper","usr/lib/iml-shell/hyprpaper-ipc"}
    return files,links,binaries

def audit_names(lines,expected_paths):
    """Audit archive member names, not tar permissions/content. No extraction."""
    dirs={str(parent) for name in expected_paths for parent in PurePosixPath(name).parents if str(parent)!="."}
    seen=set(); metadata=set()
    for raw in lines:
        if raw in (".","./"): continue
        name=raw.removeprefix("./")
        directory=name.endswith("/")
        name=name.rstrip("/")
        parts=name.split("/")
        if not name or name.startswith("/") or any(x in ("",".","..") for x in parts):
            raise ValueError("Unsafe archive path")
        if name in META and not directory:
            if name in metadata: raise ValueError("Duplicate archive metadata")
            metadata.add(name); continue
        if directory:
            if name not in dirs: raise ValueError("Unexpected archive directory: "+name)
            continue
        if name not in expected_paths: raise ValueError("Unexpected archive member: "+name)
        if name in seen: raise ValueError("Duplicate archive member: "+name)
        seen.add(name)
    missing=expected_paths-seen
    if missing: raise ValueError("Missing archive member: "+sorted(missing)[0])
    if ".PKGINFO" not in metadata: raise ValueError("Missing package metadata")
    return len(seen)

def installed_errors(base,files,links,binaries):
    errors=[]
    for rel,source in files.items():
        p=base/rel
        if p.is_symlink() or not p.is_file() or sha(p)!=sha(source):
            errors.append("Missing/changed file: "+rel)
            continue
        mode=0o755 if rel.startswith("usr/share/iml-shell/scripts/iml-") and ("usr/bin/"+p.name) in links else 0o644
        if stat.S_IMODE(p.stat().st_mode)!=mode: errors.append("Mode differs: "+rel)
    for rel,target in links.items():
        p=base/rel
        if not p.is_symlink() or os.readlink(p)!=target: errors.append("Symlink differs: "+rel)
    for rel in binaries:
        p=base/rel
        if p.is_symlink() or not p.is_file() or not os.access(p,os.X_OK):
            errors.append("Missing executable: "+rel); continue
        with p.open("rb") as f:
            if f.read(4)!=b"\x7fELF": errors.append("Not ELF: "+rel)
    return errors

def log_status(path,now,max_age=1800):
    age=now-path.stat().st_mtime
    latest=None; count=0
    with path.open(errors="replace") as f:
        for line in f:
            line=line.lower()
            if "failed to load configuration" in line: latest="FAIL"; count+=1
            elif "configuration loaded" in line: latest="PASS"; count+=1
    if latest=="FAIL": return "FAIL","Latest configuration load event failed"
    if age < -5 or age > max_age or latest is None:
        return "PENDING","No recent configuration-loaded event"
    return "PASS",f"Recent successful log event ({count} load events); owner must confirm log belongs to tested instance"

def emit(report,path):
    if path.exists() or path.is_symlink(): raise ValueError("Evidence output already exists; choose new path")
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("x",encoding="utf-8") as f:
        json.dump(report,f,indent=2,ensure_ascii=False); f.write("\n")
    print("Evidence:",path)

def capture(a):
    if a.output.exists() or a.output.is_symlink(): raise ValueError("Evidence output already exists; choose new path")
    freeze=runpy.run_path(str(ROOT/"tests/release_gate.py"))
    static=json.loads(a.static_report.read_text())
    changed=freeze["verify_report"](static,freeze["fingerprint"](ROOT))
    if changed: raise ValueError("Static freeze changed; rerun static gate first")
    files,links,binaries=expected(ROOT)
    expected_paths=set(files)|set(links)|binaries
    pkg=a.package.resolve(strict=True)
    if not pkg.is_file(): raise ValueError("Package must be a file")
    report={"schema":1,"kind":"iml-vm-phase","phase":a.phase,"timestamp_utc":datetime.datetime.now(datetime.timezone.utc).isoformat(),
            "source_id":static["source_id"],"package_sha256":sha(pkg),"checks":[],"manual_gates":"PENDING"}
    def check(name,status,detail=""):
        report["checks"].append(dict(name=name,status=status,detail=detail))
        print(status,name,detail,flush=True)
    versions=run("pacman","-Q","quickshell","hyprland")
    report["environment"]={"kernel":os.uname().release,"architecture":os.uname().machine,
                           "packages":versions.stdout.strip().splitlines() if versions else []}
    virt=run("systemd-detect-virt","--vm")
    check("vm-detected","PASS" if virt and virt.returncode==0 else "PENDING",
          virt.stdout.strip() if virt and virt.returncode==0 else "VM identity not confirmed")
    info=run("pacman","-Qp","--",str(pkg))
    label=info.stdout.strip().split() if info and info.returncode==0 else []
    check("package-identity","PASS" if len(label)==2 and label[0]=="iml-shell" else "FAIL",
          " ".join(label) if label else "Cannot identify package")
    archive=run("bsdtar","-tf",str(pkg))
    try:
        if not archive or archive.returncode!=0: raise ValueError("bsdtar could not list archive")
        n=audit_names(archive.stdout.splitlines(),expected_paths)
        check("archive-paths","PASS",str(n)+" expected members; no hooks/stock paths")
    except ValueError as e: check("archive-paths","FAIL",str(e))
    q=run("pacman","-Q","iml-shell")
    present=bool(q and q.returncode==0)
    absent=bool(q and q.returncode==1 and "was not found" in q.stderr)
    need_installed=a.phase in ("installed","runtime")
    check("package-state","PASS" if (present if need_installed else absent) else "FAIL",
          "installed" if present else ("absent" if absent else "unknown package state"))
    if need_installed:
        check("package-version","PASS" if q and label and q.stdout.strip().split()==label else "FAIL","Installed package must match artifact version")
        k=run("pacman","-Qk","iml-shell")
        check("pacman-integrity","PASS" if k and k.returncode==0 else "FAIL")
        errors=installed_errors(Path("/"),files,links,binaries)
        check("installed-content","PASS" if not errors else "FAIL","; ".join(errors[:8]))
    else:
        remaining=[x for x in expected_paths if os.path.lexists("/"+x)]
        check("owned-paths-absent","PASS" if not remaining else "FAIL","; ".join(sorted(remaining)[:8]))
    # Compare stock executable and optional user-owned sentinel across phases, never delete anything.
    stock=shutil.which("hyprpaper")
    report["stock_hyprpaper_sha256"]=sha(Path(stock)) if stock and Path(stock).is_file() else None
    report["sentinel_sha256"]=sha(a.sentinel) if a.sentinel and a.sentinel.is_file() else None
    check("user-data-sentinel","PASS" if report["sentinel_sha256"] else "PENDING","Provide an existing dummy user file via --sentinel")
    if a.phase=="runtime":
        session=bool(os.environ.get("HYPRLAND_INSTANCE_SIGNATURE") and os.environ.get("WAYLAND_DISPLAY"))
        check("hyprland-session","PASS" if session else "PENDING")
        instances=run(sys.executable,str(ROOT/"scripts/iml-instances.py"),"list",str(INSTALLED)) if session else None
        pids=instances.stdout.split() if instances and instances.returncode==0 else []
        one=len(pids)==1 and pids[0].isdecimal()
        check("single-packaged-iml","PASS" if one else "PENDING" if not pids else "FAIL",f"{len(pids)} exact matches")
        if one:
            for action in ("capabilities","syncStatus"):
                r=run("qs","-p",str(INSTALLED/"shell.qml"),"ipc","call","shell",action)
                try:
                    value=json.loads(r.stdout.strip()) if r and r.returncode==0 else None
                    check("ipc-"+action,"PASS" if isinstance(value,dict) else "FAIL","JSON object; values not published")
                except (ValueError,TypeError): check("ipc-"+action,"FAIL","Invalid JSON reply")
        else:
            check("ipc-capabilities","PENDING");check("ipc-syncStatus","PENDING")
        if session:
            rt=Path(os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}")
            sock=rt/"hypr"/os.environ["HYPRLAND_INSTANCE_SIGNATURE"]/".iml-hyprpaper.sock"
            check("private-wallpaper-socket","PASS" if sock.is_socket() else "PENDING","Apply a test wallpaper before capture")
        else: check("private-wallpaper-socket","PENDING")
        if a.log and a.log.is_file():
            status,detail=log_status(a.log,time.time())
            check("fresh-load-log",status,detail)
        else: check("fresh-load-log","PENDING","Supply --log for tested ImL instance")
    report["automated_status"]="FAIL" if any(c["status"]=="FAIL" for c in report["checks"]) else "PENDING" if any(c["status"]=="PENDING" for c in report["checks"]) else "PASS"
    emit(report,a.output)
    print("Automated phase:",report["automated_status"],"— manual acceptance remains PENDING")
    return {"PASS":0,"FAIL":1,"PENDING":2}[report["automated_status"]]

def compare(reports):
    if [r.get("phase") for r in reports]!=list(PHASES) or any(r.get("schema")!=1 or r.get("kind")!="iml-vm-phase" for r in reports):
        raise ValueError("Supply the four phase reports in preinstall, installed, runtime, removed order")
    for key in ("source_id","package_sha256"):
        if not reports[0].get(key) or len({r.get(key) for r in reports})!=1: raise ValueError("Phase mismatch: "+key)
    if any(r.get("environment")!=reports[0].get("environment") for r in reports):
        raise ValueError("Phase environment changed; repeat under the same VM stack")
    for key in ("stock_hyprpaper_sha256","sentinel_sha256"):
        if len({r.get(key) for r in reports})!=1: raise ValueError("Preservation mismatch: "+key)
    for r in reports:
        checks=r.get("checks",[])
        names={c.get("name") for c in checks}
        required={"vm-detected","package-identity","archive-paths","package-state","user-data-sentinel"}
        required |= {"package-version","pacman-integrity","installed-content"} if r["phase"] in ("installed","runtime") else {"owned-paths-absent"}
        if r["phase"]=="runtime": required |= {"hyprland-session","single-packaged-iml","ipc-capabilities","ipc-syncStatus","private-wallpaper-socket","fresh-load-log"}
        if names!=required or len(checks)!=len(required) or any(c.get("status") not in ("PASS","FAIL","PENDING") for c in checks):
            raise ValueError("Incomplete/invalid phase evidence")
        actual="FAIL" if any(c["status"]=="FAIL" for c in checks) else "PENDING" if any(c["status"]=="PENDING" for c in checks) else "PASS"
        if actual!=r.get("automated_status"): raise ValueError("Inconsistent phase status")
    if any(r.get("automated_status")=="FAIL" for r in reports): return "FAIL"
    if any(r.get("automated_status")!="PASS" for r in reports) or not reports[0].get("sentinel_sha256"): return "PENDING"
    return "PASS"

def main():
    p=argparse.ArgumentParser(description=__doc__)
    sub=p.add_subparsers(dest="cmd",required=True)
    c=sub.add_parser("capture")
    c.add_argument("--phase",choices=PHASES,required=True)
    for name in ("package","static-report","output"): c.add_argument("--"+name,type=Path,required=True)
    c.add_argument("--sentinel",type=Path);c.add_argument("--log",type=Path)
    v=sub.add_parser("compare");v.add_argument("reports",nargs=4,type=Path)
    a=p.parse_args()
    try:
        if a.cmd=="capture": return capture(a)
        status=compare([json.loads(x.read_text()) for x in a.reports])
        print("Automated phase comparison:",status,"— manual UI/compatibility and release approval still PENDING")
        return {"PASS":0,"FAIL":1,"PENDING":2}[status]
    except (OSError,ValueError,RuntimeError,TypeError,KeyError) as e:
        print("VM evidence:",e,file=sys.stderr); return 1

if __name__=="__main__":
    raise SystemExit(main())
