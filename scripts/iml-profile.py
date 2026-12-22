#!/usr/bin/env python3
"""Read-only Linux /proc sampler for ImL's explicit instance and wallpaper backend."""
import argparse
import importlib.util
import json
import os
import sys
sys.dont_write_bytecode = True
from pathlib import Path
import time

HERE = Path(__file__).resolve().parent
HZ = os.sysconf("SC_CLK_TCK")
PAGE = os.sysconf("SC_PAGE_SIZE")

def identity(pid):
    p = Path("/proc") / str(pid)
    try:
        if p.stat().st_uid != os.getuid():
            return None
        raw = (p / "stat").read_text()
        fields = raw[raw.rindex(")") + 2:].split()
        return {"pid": pid, "ppid": int(fields[1]), "start": int(fields[19]),
                "ticks": int(fields[11]) + int(fields[12]),
                "child_ticks": int(fields[13]) + int(fields[14]),
                "rss_mib": max(0, int(fields[21])) * PAGE / 1048576}
    except (OSError, ValueError, IndexError):
        return None

def extras(row, pss=False):
    p = Path("/proc") / str(row["pid"])
    out = dict(row, switches=None, pss_mib=None)
    try:
        status = (p/"status").read_text().splitlines()
        counts = [int(line.split()[1]) for line in status if line.startswith(
            ("voluntary_ctxt_switches:", "nonvoluntary_ctxt_switches:"))]
        if len(counts) == 2:
            out["switches"] = sum(counts)
    except (OSError, ValueError, IndexError):
        pass
    if pss:
        try:
            for line in (p/"smaps_rollup").read_text().splitlines():
                if line.startswith("Pss:"):
                    out["pss_mib"] = int(line.split()[1])/1024
                    break
        except (OSError, ValueError, IndexError):
            pass
    again = identity(row["pid"])
    return out if again and again["start"] == row["start"] else None

def delta(first, last, dt):
    if not first or not last or first["start"] != last["start"] or first["pid"] != last["pid"] or dt <= 0:
        return None
    ticks = last["ticks"] - first["ticks"]
    children = last["child_ticks"] - first["child_ticks"]
    if ticks < 0 or children < 0:
        return None
    a,b = first.get("switches"), last.get("switches")
    return {"cpu_pct_one_core": ticks/HZ/dt*100,
            "reaped_child_cpu_pct_one_core": children/HZ/dt*100,
            "main_thread_context_switches_per_s": (b-a)/dt if a is not None and b is not None and b >= a else None,
            "rss_mib": last["rss_mib"]}

def children_of(rows, roots):
    descendants = set()
    frontier = set(roots)
    while frontier:
        next_level = {pid for pid,row in rows.items() if row["ppid"] in frontier
                      and pid not in descendants and pid not in roots}
        descendants.update(next_level)
        frontier = next_level
    return descendants

def scan():
    rows = {}
    for p in Path("/proc").iterdir():
        if p.name.isdecimal():
            row = identity(int(p.name))
            if row: rows[row["pid"]] = row
    return rows

def sample(roots, pss=False):
    rows = scan()
    if any(pid not in rows or rows[pid]["start"] != start for pid,start in roots.values()):
        raise RuntimeError("Tracked instance exited or changed during capture; repeat after stable startup")
    result = {name: extras(rows[pid], pss) for name,(pid,_) in roots.items()}
    if any(not result[name] for name in roots):
        raise RuntimeError("Tracked instance disappeared during capture")
    root_pids = {pid for pid,_ in roots.values()}
    children = children_of(rows,root_pids)
    # Keep transient descendants separate. Sampling cannot count short-lived forks reliably.
    result["sampled_descendant_count"] = len(children)
    result["sampled_descendant_rss_mib"] = sum(rows[pid]["rss_mib"] for pid in children)
    return result

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=Path, default=HERE.parent)
    ap.add_argument("--pid", type=int, help="Explicit same-user qs PID when automatic matching fails (manual selection)")
    ap.add_argument("--seconds", type=int, default=30)
    ap.add_argument("--label", default="idle")
    ap.add_argument("--output", type=Path, required=True, help="New JSON report; refuses overwrite")
    a=ap.parse_args()
    if not 3 <= a.seconds <= 600: ap.error("--seconds must be 3..600")
    if a.output.exists() or a.output.is_symlink(): ap.error("output exists; choose fresh path")
    try:
        target=(a.root.expanduser()/"shell.qml").resolve(strict=True)
        spec=importlib.util.spec_from_file_location("iml_instances",target.parent/"scripts/iml-instances.py")
        mod=importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
        if a.pid is None:
            pids=[int(p.name) for p in mod.matches(target)]
            if len(pids)!=1:
                raise RuntimeError(f"Expected one exact ImL instance, found {len(pids)}. Use --pid only after checking the process manually.")
            pid=pids[0]
        else:
            pid=a.pid
            path=Path("/proc")/str(pid)
            if not identity(pid) or Path(os.readlink(path/"exe")).name not in ("qs","quickshell"):
                raise RuntimeError("Manual PID must be same-user qs/quickshell")
            print("Manual PID selection: verify this is ImL, not Caelestia.")
        roots={}
        def add(name,pid):
            row=identity(pid)
            if not row: raise RuntimeError("Process vanished before measurement")
            roots[name]=(pid,row["start"])
        add("shell",pid)
        config=Path(os.environ.get("XDG_CONFIG_HOME") or str(Path.home()/".config"))
        wp=(config/"iml-shell/wallpaper/hyprpaper.conf").resolve()
        backend=list(mod.matches(wp,mod.owned_wallpaper))
        for i,p in enumerate(sorted(backend,key=lambda p:int(p.name))):
            add("wallpaper"+str(i+1),int(p.name))
        first=sample(roots,True)
        begin=time.monotonic()
        previous=first; previous_time=begin
        records=[]
        print(f"Sampling {', '.join(roots)} for {a.seconds}s ({a.label}); no signals or IPC sent.",flush=True)
        for i in range(1,a.seconds+1):
            time.sleep(max(0,begin+i-time.monotonic()))
            current=sample(roots,i==a.seconds)
            now=time.monotonic()
            record={"elapsed_s":now-begin, "groups":{k:delta(previous[k],current[k],now-previous_time) for k in roots},
                    "sampled_descendant_count":current["sampled_descendant_count"],
                    "sampled_descendant_rss_mib":current["sampled_descendant_rss_mib"]}
            if any(v is None for v in record["groups"].values()): raise RuntimeError("Invalid process delta")
            records.append(record); previous=current; previous_time=now
        summary={}
        for k in roots:
            total=delta(first[k],current[k],now-begin)
            summary[k]=dict(total, rss_start_mib=first[k]["rss_mib"], rss_peak_sampled_mib=max([first[k]["rss_mib"]]+[r["groups"][k]["rss_mib"] for r in records]),
                            pss_start_mib=first[k]["pss_mib"],pss_end_mib=current[k]["pss_mib"])
        report={"label":a.label,"timestamp_utc":time.strftime("%Y-%m-%dT%H:%M:%SZ",time.gmtime()),"seconds":now-begin,
                "manual_pid":a.pid is not None,"summary":summary, "samples":records,
                "limitations":["CPU percent is per logical core; child CPU is reaped-child accounting, not additive to separately sampled wallpaper.",
                               "RSS is not unique memory; PSS endpoints may be unavailable.",
                               "Context switches are main-thread counters, not hardware wakeups.",
                               "Descendant counts/RSS are sampled only; detached bridge and transient forks may be missed."]}
        with a.output.open("x",encoding="utf-8") as f: json.dump(report,f,indent=2); f.write("\n")
        for k,v in summary.items():
            print(f"{k}: CPU {v['cpu_pct_one_core']:.2f}% of one core, child CPU {v['reaped_child_cpu_pct_one_core']:.2f}%, RSS {v['rss_mib']:.1f} MiB")
        print("Report:",a.output)
    except (OSError,RuntimeError,ValueError) as exc:
        ap.exit(1,"ImL profile: "+str(exc)+"\n")

if __name__=="__main__":
    main()
