#!/usr/bin/env python3
"""Local build and staging only. No install, network, daemon or session actions."""
import argparse
import gzip
import hashlib
import io
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tarfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DAEMON = Path("iml hyprpaper modified/iml-hyprpaper")
IPC = Path("services/Wallpaper/IPC")
CLI = ("iml-ctl", "iml-reload", "iml-diagnostics", "iml-safemode")
SUPPORT = ("iml-paths.sh", "iml-lifecycle.sh", "iml-instances.py", "iml-profile.py")
SKIP_DIRS = {".git", ".cache", "__pycache__", "build", "cmake-build-debug", "executable", "node_modules"}
SKIP_SUFFIX = {".o", ".a", ".so", ".pyc", ".log", ".bak", ".tmp"}

def fail(message):
    raise ValueError(message)

def regular(path):
    if path.is_symlink() or not path.is_file():
        fail(f"Missing/nonregular source: {path}")
    return path

def files_below(directory):
    if not directory.exists():
        return
    if directory.is_symlink() or not directory.is_dir():
        fail(f"Invalid source directory: {directory}")
    for current, dirs, filenames in os.walk(directory):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS and not d.startswith("."))
        for d in dirs:
            if (Path(current) / d).is_symlink():
                fail(f"Unexpected source symlink: {Path(current) / d}")
        for name in sorted(filenames):
            p = Path(current) / name
            if name.startswith(".") or p.suffix in SKIP_SUFFIX or name.endswith("~"):
                continue
            yield regular(p)

def check(root):
    daemon = root / DAEMON
    for name in ("CMakeLists.txt", "VERSION", "LICENSE"):
        if not regular(daemon / name).stat().st_size:
            fail(f"Empty daemon source: {daemon/name}")
    for name in ("CMakeLists.txt", "helper/main.cpp", "generated/hyprpaper_core-client.cpp",
                 "generated/hyprpaper_core-client.hpp", "generated/hyprpaper_core-spec.hpp",
                 "protocol/hyprpaper_core.xml"):
        if not regular(root / IPC / name).stat().st_size:
            fail(f"Empty IPC source: {root/IPC/name}")
    protocol = (root / IPC / "protocol/hyprpaper_core.xml").read_bytes()
    spec = ET.fromstring(protocol)
    if spec.tag != "protocol" or spec.get("name") != "hyprpaper_core" or spec.get("version") != "2":
        fail("Unexpected helper protocol; expected hyprpaper_core v2")
    daemon_files = list(files_below(daemon))
    copies = [p for p in daemon_files if p.name == "hyprpaper_core.xml"]
    if not copies or not any(p.read_bytes().replace(b"\r\n",b"\n") == protocol.replace(b"\r\n",b"\n") for p in copies):
        fail("Daemon and helper XML differ or daemon XML missing")
    for directory in (daemon, root / IPC / "helper"):
        if not any(b".iml-hyprpaper.sock" in p.read_bytes() for p in files_below(directory)
                   if p.suffix in (".cpp", ".cc", ".cxx", ".hpp", ".h")):
            fail(f"Private socket marker missing: {directory}")
    regular(root / "shell.qml")
    for name in CLI + SUPPORT:
        regular(root / "scripts" / name)
    if not (root / "config/qmldir").is_file():
        print("NOTE: config/qmldir absent; QML import/load must be checked in runtime gate")
    print("PASS: daemon source, license, private socket and helper protocol v2")

def runtime_files(root):
    yield regular(root / "shell.qml")
    for d in ("config", "core", "services", "surfaces", "components"):
        for p in files_below(root / d):
            if (p.suffix in (".qml", ".js", ".mjs", ".qmltypes") or p.name == "qmldir"
                or p == root / "config/settings.example.json") and p.stat().st_size:
                yield p
    for d in ("fonts", "icons", "images", "sounds"):
        for p in files_below(root / "assets" / d):
            if p.suffix.lower() in (".ttf", ".otf", ".woff", ".woff2", ".svg", ".png",
                                    ".jpg", ".jpeg", ".webp", ".ico", ".ogg", ".wav", ".mp3"):
                yield p
    for name in CLI + SUPPORT:
        yield regular(root / "scripts" / name)
    for p in files_below(root / "docs"):
        if p.suffix in (".md", ".txt") and p.stat().st_size:
            yield p
    if (root / "README.md").is_file():
        yield regular(root / "README.md")

def source_files(root):
    paths = set(runtime_files(root))
    paths.add(regular(root / "scripts/iml-package.py"))
    paths.add(regular(root / "packaging/PKGBUILD"))
    for p in files_below(root / IPC):
        if p.suffix in (".cpp", ".hpp", ".h", ".xml") or p.name == "CMakeLists.txt":
            paths.add(p)
    for p in files_below(root / DAEMON):
        with p.open("rb") as f:
            if f.read(4) == b"\x7fELF":
                continue
        if p.suffix == ".so" or re.search(r"\.so\.\d",p.name):
            continue
        paths.add(p)
    for p in files_below(root / "tests"):
        if p.suffix in (".py", ".js", ".json"):
            paths.add(p)
    # Bridge provisioning remains separate: no network-facing process in package.
    if (root / "LICENSE").is_file():
        paths.add(regular(root / "LICENSE"))
    return sorted(paths, key=lambda p: p.relative_to(root).as_posix())

def empty_dir(path):
    if path.is_symlink() or (path.exists() and (not path.is_dir() or any(path.iterdir()))):
        fail(f"Destination must be a new or empty directory: {path}")
    if path.resolve() in (Path("/"), Path.home().resolve(), ROOT):
        fail(f"Unsafe destination: {path}")
    path.mkdir(parents=True, exist_ok=True)
    return path.resolve()

def snapshot(root, output):
    check(root)
    paths = source_files(root)
    out = empty_dir(output)
    # Archive content and metadata stable for an identical source snapshot.
    temp = out / "iml-shell-source.tar.gz"
    with temp.open("wb") as raw, gzip.GzipFile(filename="", mode="wb", fileobj=raw, mtime=0) as gz:
        with tarfile.open(fileobj=gz, mode="w") as tar:
            for p in paths:
                name = "iml-shell-source/" + p.relative_to(root).as_posix()
                content = p.read_bytes()
                info = tarfile.TarInfo(name)
                info.size = len(content)
                info.mode = 0o755 if p.stat().st_mode & 0o111 else 0o644
                info.mtime = info.uid = info.gid = 0
                tar.addfile(info, io.BytesIO(content))
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    final = out / f"iml-shell-source-{digest[:16]}.tar.gz"
    temp.rename(final)
    template = regular(root / "packaging/PKGBUILD").read_text()
    if template.count("@SOURCE@") != 1 or template.count("@SHA256@") != 1:
        fail("Invalid PKGBUILD template")
    (out / "PKGBUILD").write_text(template.replace("@SOURCE@", final.name).replace("@SHA256@", digest))
    print(f"Local package source: {out}")
    print(f"SHA256: {digest}")

def build(root, output):
    check(root)
    out = empty_dir(output)
    for source, directory, target in ((root / IPC, out / "helper", "hyprpaper-ipc"),
                                      (root / DAEMON, out / "daemon", "hyprpaper")):
        subprocess.run(["cmake", "-S", str(source), "-B", str(directory), "-G", "Ninja",
                        "-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_INSTALL_PREFIX=/usr",
                        "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"], check=True)
        subprocess.run(["cmake", "--build", str(directory), "--target", target], check=True)
    # No cmake --install on the upstream daemon: it would use stock names.
    # Verify that each target produced exactly one executable ELF.
    for directory, target in ((out / "helper", "hyprpaper-ipc"), (out / "daemon", "hyprpaper")):
        find_binary(directory, target)
    print("PASS: isolated compile; no binaries installed or run")

def find_binary(directory, name):
    candidates = []
    for p in directory.rglob(name):
        if p.is_file() and not p.is_symlink() and os.access(p, os.X_OK):
            with p.open("rb") as f:
                if f.read(4) == b"\x7fELF":
                    candidates.append(p)
    if len(candidates) != 1:
        fail(f"Expected exactly one compiled ELF {name} in {directory}; got {len(candidates)}")
    return candidates[0]

def stage(root, builddir, dest):
    check(root)
    helper = find_binary(builddir / "helper", "hyprpaper-ipc")
    daemon = find_binary(builddir / "daemon", "hyprpaper")
    runtime = list(runtime_files(root))
    out = empty_dir(dest)
    share = out / "usr/share/iml-shell"
    def copy(src, target, mode=0o644):
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, target)
        target.chmod(mode)
    for p in runtime:
        rel = p.relative_to(root)
        mode = 0o755 if rel.parts[0] == "scripts" and rel.name in CLI else 0o644
        copy(p, share / rel, mode)
    # Package copies are owned by pacman, independent of developer binaries.
    copy(helper, out / "usr/lib/iml-shell/hyprpaper-ipc", 0o755)
    copy(daemon, out / "usr/lib/iml-shell/iml-hyprpaper", 0o755)
    bin_dir = out / "usr/bin"
    bin_dir.mkdir(parents=True, exist_ok=True)
    for name in CLI:
        (bin_dir / name).symlink_to(f"../share/iml-shell/scripts/{name}")
    licenses = out / "usr/share/licenses/iml-shell"
    copy(root / DAEMON / "LICENSE", licenses / "hyprpaper-LICENSE")
    copy(root / IPC / "protocol/hyprpaper_core.xml", licenses / "hyprpaper_core.xml")
    if (root / "LICENSE").is_file():
        copy(regular(root / "LICENSE"), licenses / "ImL-LICENSE")
    else:
        print("WARN: ImL project license not present; local testing only, release blocked")
    print(f"PASS: staged package at {out}; no stock files, services or user files installed")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("check")
    s = sub.add_parser("snapshot"); s.add_argument("--output", required=True, type=Path)
    b = sub.add_parser("build"); b.add_argument("--build-dir", required=True, type=Path)
    p = sub.add_parser("stage")
    p.add_argument("--build-dir", required=True, type=Path); p.add_argument("--dest", required=True, type=Path)
    args = parser.parse_args()
    try:
        if args.command == "check": check(ROOT)
        elif args.command == "snapshot": snapshot(ROOT, args.output)
        elif args.command == "build": build(ROOT, args.build_dir)
        elif args.command == "stage": stage(ROOT, args.build_dir, args.dest)
    except (OSError, ValueError, ET.ParseError, subprocess.CalledProcessError) as e:
        print("ImL packaging:", e, file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
