#!/usr/bin/env python3

import argparse
import ast
import fcntl
import os
import runpy
import signal
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
scripts = root / "scripts"
names = ("ctl", "reload", "diagnostics", "safemode")

failures = []
pending = []


def check(name, condition, detail=""):
    print(("PASS" if condition else "FAIL") + " " + name
          + (" - " + detail if detail else ""))

    if not condition:
        failures.append(name)


def defer(name, detail):
    print("PENDING " + name + " - " + detail)
    pending.append(name)


def run(name, flag, env=None, cwd=None):
    return subprocess.run(
        ["bash", str(scripts / ("iml-" + name)), flag],
        env=env, cwd=cwd, capture_output=True,
        text=True, timeout=10
    )


parser = argparse.ArgumentParser()
parser.add_argument("--log", type=Path)
args = parser.parse_args()

# 1. Syntax and platform support

for path in sorted(scripts.glob("iml-*")):
    if path.suffix == ".py":
        try:
            ast.parse(path.read_text())
            check("Python syntax " + path.name, True)
        except SyntaxError as error:
            check("Python syntax " + path.name, False, str(error))

    elif path.is_file():
        check("Bash syntax " + path.name,
              subprocess.run(["bash", "-n", str(path)]).returncode == 0)

try:
    fd = os.pidfd_open(os.getpid())
    os.close(fd)
    check("pidfd support", hasattr(signal, "pidfd_send_signal"))
except (AttributeError, OSError) as error:
    check("pidfd support", False, str(error))

base = dict(os.environ)
base.pop("IML_SHELL_DIR", None)

with tempfile.TemporaryDirectory(prefix="iml-gate-") as tmp:
    t = Path(tmp)
    override = t / "config with spaces"
    override.mkdir()
    (override / "shell.qml").touch()

    # 2. Path resolver

    for name in names:
        r = run(name, "--print-shell-dir", base, t)
        check("resolver " + name,
              r.returncode == 0 and r.stdout.strip() == str(root))

        r = run(name, "--print-shell-dir",
                dict(base, IML_SHELL_DIR=str(override)), t)

        check("override " + name,
              r.returncode == 0 and r.stdout.strip() == str(override))

        r = run(name, "--print-shell-dir",
                dict(base, IML_SHELL_DIR=str(t / "missing")), t)

        check("invalid override " + name,
              r.returncode != 0 and "invalid IML_SHELL_DIR" in r.stderr)

    # 3. Isolated lifecycle lock

    env = dict(base, XDG_RUNTIME_DIR=tmp)

    for name in ("reload", "safemode"):
        r = run(name, "--check-lifecycle", env)

        check("lock " + name,
              r.returncode == 0 and "lock: OK" in r.stdout)

    with (t / "iml-shell-lifecycle.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)

        for name in ("reload", "safemode"):
            r = run(name, "--check-lifecycle", env)

            check("busy lock " + name,
                  r.returncode != 0 and "already running" in r.stderr)

    # 4. Synthetic process ownership tests

    funcs = runpy.run_path(str(scripts / "iml-instances.py"))

    fake = t / "123"
    fake.mkdir()

    (fake / "cwd").symlink_to(root)
    (fake / "exe").symlink_to(t / "qs")

    key = "HYPRLAND_INSTANCE_SIGNATURE"
    previous = os.environ.get(key)
    os.environ[key] = "iml-gate-fixture"

    try:
        (fake / "environ").write_bytes(
            os.fsencode(key + "=iml-gate-fixture") + b"\0")

        def cmd(*items):
            (fake / "cmdline").write_bytes(
                b"\0".join(map(os.fsencode, items)) + b"\0")

        target = (root / "shell.qml").resolve()

        cmd("qs", "-p", str(target))
        check("owned ImL fixture", funcs["owned"](fake, target))

        cmd("qs", "-c", "caelestia", "-n", "-d")
        check("Caelestia excluded", not funcs["owned"](fake, target))

        cmd("qs", "-p", str(override / "shell.qml"))
        check("other config excluded", not funcs["owned"](fake, target))

        cmd("qs", "-p", str(target), "ipc", "call")
        check("IPC client excluded", not funcs["owned"](fake, target))

        cmd("qs", "-p", str(target))

        (fake / "environ").write_bytes(
            os.fsencode(key + "=other-session") + b"\0")

        check("other session excluded", not funcs["owned"](fake, target))

        (fake / "environ").write_bytes(
            os.fsencode(key + "=iml-gate-fixture") + b"\0")

        (fake / "exe").unlink()
        (fake / "exe").symlink_to(t / "iml-hyprpaper")

        conf = (override / "hyprpaper.conf").resolve()

        cmd("iml-hyprpaper", "--config", str(conf))

        check("owned wallpaper fixture",
              funcs["owned_wallpaper"](fake, conf))

        (fake / "exe").unlink()
        (fake / "exe").symlink_to(t / "hyprpaper")

        check("stock Hyprpaper excluded",
              not funcs["owned_wallpaper"](fake, conf))

    finally:
        if previous is None:
            os.environ.pop(key, None)
        else:
            os.environ[key] = previous

# 5. Live instance inspection (read-only)

if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE") or os.environ.get("WAYLAND_DISPLAY"):

    results = [run(n, "--list-instances", base) for n in names]
    sets = [set(r.stdout.split()) for r in results]

    valid = (
        all(r.returncode == 0 for r in results)
        and all(p.isdecimal() for x in sets for p in x)
    )

    check("live instance query", valid)

    if valid:
        check("live instance agreement",
              all(x == sets[0] for x in sets))

        if not sets[0]:
            defer("live ImL", "start ImL normally, then rerun")
        else:
            check("single live ImL", len(sets[0]) == 1,
                  "PID " + " ".join(sorted(sets[0])))

else:
    defer("live ImL", "outside a Hyprland/Wayland session")

# 6. Configuration load evidence

if args.log is None:
    defer("configuration load", "supply --log with a fresh ImL log")

else:
    try:
        events = [
            line for line in args.log.read_text(errors="replace").splitlines()
            if "configuration loaded" in line.lower()
            or "failed to load configuration" in line.lower()
        ]

        check("latest config event in supplied log",
              bool(events) and "failed to load" not in events[-1].lower(),
              events[-1].strip() if events else "no load event")

    except OSError as error:
        check("configuration log", False, str(error))

print("\nResult:",
      "FAIL" if failures else
      "PENDING LIVE EVIDENCE" if pending else "CHECKS PASS")

raise SystemExit(1 if failures else 2 if pending else 0)
