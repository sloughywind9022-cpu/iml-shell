#!/usr/bin/env python3
"""Local build and staging only. No install, network, daemon or session actions."""
import argparse
import gzip
import hashlib
import io
import json
import stat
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
    for name in ("CMakeLists.txt", "VERSION", "LICENSE", "systemd/hyprpaper.service.in",
                 "protocols/wlr-layer-shell-unstable-v1.xml"):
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

def check_release(root):
    """Check owner-supplied metadata, not legal approval or runtime acceptance."""
    for rel in ("LICENSE", "docs/third-party-notices.md", "packaging/release-metadata.json"):
        if not regular(root / rel).stat().st_size:
            fail("Missing or empty release evidence: " + rel)
    metadata = json.loads((root / "packaging/release-metadata.json").read_text())
    if not isinstance(metadata, dict):
        fail("Release metadata must be a JSON object")
    version = metadata.get("pkgver")
    release = metadata.get("pkgrel")
    project_license = metadata.get("project_license")
    if not isinstance(version, str) or not re.fullmatch(r"[0-9][A-Za-z0-9._+]*", version):
        fail("Invalid pkgver: use a packaging-safe version without hyphen")
    if type(release) is not int or release < 1:
        fail("Invalid pkgrel: positive integer required")
    if not isinstance(project_license, str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.+-]*", project_license):
        fail("Owner must supply a project license identifier")
    if metadata.get("provenance_reviewed") is not True:
        fail("Owner must review third-party notices before release")
    extra = metadata.get("additional_licenses", [])
    if not isinstance(extra, list) or any(not isinstance(x, str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.+-]*", x) for x in extra):
        fail("Invalid additional license identifiers")
    return version, release, sorted({project_license, "BSD-3-Clause", *extra})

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
    for rel in ("packaging/release-metadata.json", "packaging/release-metadata.example.json", "packaging/files.list"):
        if (root / rel).exists():
            paths.add(regular(root / rel))
    for p in files_below(root / IPC):
        if p.suffix in (".cpp", ".hpp", ".h", ".xml") or p.name == "CMakeLists.txt":
            paths.add(p)
    daemon = root / DAEMON
    for rel in ("CMakeLists.txt", "VERSION", "LICENSE", "README.md", "systemd/hyprpaper.service.in",
                "flake.nix", "flake.lock"):
        if (daemon / rel).is_file():
            paths.add(regular(daemon / rel))
    for folder, suffixes in (("src", {".cpp", ".cc", ".cxx", ".h", ".hpp", ".hh"}),
                             ("protocols", {".xml"}), ("hw-protocols", {".xml"}), ("nix", {".nix"})):
        for p in files_below(daemon / folder):
            if p.suffix in suffixes:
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

def snapshot(root, output, release=False):
    check(root)
    version, rel, license_ids = check_release(root) if release else ("0.1.0", 1, ["custom"])
    # Validate all template placeholders before writing the destination.
    template = regular(root / "packaging/PKGBUILD").read_text()
    for token in ("@SOURCE@", "@SHA256@", "@PKGVER@", "@PKGREL@", "@LICENSE@", "@RELEASE@"):
        if template.count(token) != 1: fail("Invalid PKGBUILD template token: " + token)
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
    recipe = template.replace("@SOURCE@", final.name).replace("@SHA256@", digest)
    recipe = recipe.replace("@PKGVER@", version).replace("@PKGREL@", str(rel))
    recipe = recipe.replace("@LICENSE@", " ".join("'" + x + "'" for x in license_ids))
    recipe = recipe.replace("@RELEASE@", "1" if release else "0")
    (out / "PKGBUILD").write_text(recipe)
    print(f"Local package source: {out}")
    print(f"SHA256: {digest}")

def build(root, output, release=False):
    check(root)
    if release: check_release(root)
    out = empty_dir(output)
    # The upstream CMake generators write bindings into CMAKE_SOURCE_DIR.
    # Compile from isolated copies so developer source/freeze fingerprints stay intact.
    work = out / "source"
    for path in source_files(root):
        rel = path.relative_to(root)
        if rel.is_relative_to(IPC) or rel.is_relative_to(DAEMON):
            target = work / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, target)
    env = dict(os.environ, GIT_CEILING_DIRECTORIES=str(out))
    for source, directory, target in ((work / IPC, out / "helper", "hyprpaper-ipc"),
                                      (work / DAEMON, out / "daemon", "hyprpaper")):
        subprocess.run(["cmake", "-S", str(source), "-B", str(directory), "-G", "Ninja",
                        "-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_INSTALL_PREFIX=/usr",
                        "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"], check=True, env=env)
        subprocess.run(["cmake", "--build", str(directory), "--target", target], check=True, env=env)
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

def stage(root, builddir, dest, release=False):
    check(root)
    if release: check_release(root)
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
    copy(root / DAEMON / "protocols/wlr-layer-shell-unstable-v1.xml", licenses / "wlr-layer-shell-unstable-v1.xml")
    if (root / "docs/third-party-notices.md").is_file():
        copy(regular(root / "docs/third-party-notices.md"), licenses / "third-party-notices.md")
    if (root / "LICENSE").is_file():
        copy(regular(root / "LICENSE"), licenses / "ImL-LICENSE")
    else:
        print("WARN: ImL project license not present; local testing only, release blocked")
    audit_stage(root, out, release=release)
    print(f"PASS: staged package at {out}; no stock files, services or user files installed")

def audit_stage(root, dest, release=False):
    """Read-only check exact package-owned paths, targets, content and file modes."""
    if dest.is_symlink() or not dest.is_dir():
        fail("Invalid stage directory")
    if release: check_release(root)
    expected = {}
    share = Path("usr/share/iml-shell")
    for p in runtime_files(root):
        rel = p.relative_to(root)
        mode = 0o755 if rel.parts[0] == "scripts" and rel.name in CLI else 0o644
        expected[share / rel] = ("file", mode, p)
    for name in CLI:
        expected[Path("usr/bin") / name] = ("link", None, f"../share/iml-shell/scripts/{name}")
    for name in ("iml-hyprpaper", "hyprpaper-ipc"):
        expected[Path("usr/lib/iml-shell") / name] = ("elf", 0o755, None)
    licenses = Path("usr/share/licenses/iml-shell")
    expected[licenses / "hyprpaper-LICENSE"] = ("file", 0o644, root / DAEMON / "LICENSE")
    expected[licenses / "hyprpaper_core.xml"] = ("file", 0o644, root / IPC / "protocol/hyprpaper_core.xml")
    expected[licenses / "wlr-layer-shell-unstable-v1.xml"] = ("file", 0o644, root / DAEMON / "protocols/wlr-layer-shell-unstable-v1.xml")
    if (root / "docs/third-party-notices.md").is_file():
        expected[licenses / "third-party-notices.md"] = ("file", 0o644, root / "docs/third-party-notices.md")
    if (root / "LICENSE").is_file():
        expected[licenses / "ImL-LICENSE"] = ("file", 0o644, root / "LICENSE")
    allowed_dirs = {p for path in expected for p in path.parents if p != Path(".")}
    found = set()
    for directory, dirs, files in os.walk(dest, followlinks=False):
        for name in dirs + files:
            path=Path(directory)/name
            rel=path.relative_to(dest)
            if path.is_dir() and not path.is_symlink():
                if rel not in allowed_dirs: fail("Unexpected staged directory: " + str(rel))
                continue
            if rel not in expected: fail("Unexpected staged path: " + str(rel))
            kind, mode, value = expected[rel]
            if kind == "link":
                if not path.is_symlink() or os.readlink(path) != value:
                    fail("Invalid staged symlink: " + str(rel))
            else:
                if path.is_symlink() or not path.is_file() or stat.S_IMODE(path.stat().st_mode) != mode:
                    fail("Invalid staged type/mode: " + str(rel))
                if kind == "file" and path.read_bytes() != value.read_bytes():
                    fail("Staged content differs: " + str(rel))
                if kind == "elf":
                    with path.open("rb") as f:
                        if f.read(4) != b"\x7fELF": fail("Not a staged ELF: " + str(rel))
            found.add(rel)
    missing = set(expected) - found
    if missing: fail("Missing staged path: " + str(sorted(missing)[0]))
    print(f"PASS: audit-stage — {len(found)} exact owned files/symlinks; no unexpected paths")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    c = sub.add_parser("check"); c.add_argument("--release", action="store_true")
    s = sub.add_parser("snapshot"); s.add_argument("--output", required=True, type=Path)
    b = sub.add_parser("build"); b.add_argument("--build-dir", required=True, type=Path)
    p = sub.add_parser("stage")
    p.add_argument("--build-dir", required=True, type=Path); p.add_argument("--dest", required=True, type=Path)
    audit = sub.add_parser("audit-stage"); audit.add_argument("--dest", required=True, type=Path)
    for command in (s, b, p, audit):
        command.add_argument("--release", action="store_true")
    args = parser.parse_args()
    try:
        if args.command == "check":
            check(ROOT)
            if args.release:
                check_release(ROOT)
                print("PASS: owner-supplied release metadata (not runtime approval)")
        elif args.command == "snapshot": snapshot(ROOT, args.output, args.release)
        elif args.command == "build": build(ROOT, args.build_dir, args.release)
        elif args.command == "stage": stage(ROOT, args.build_dir, args.dest, args.release)
        elif args.command == "audit-stage": audit_stage(ROOT, args.dest, args.release)
    except (OSError, ValueError, ET.ParseError, subprocess.CalledProcessError) as e:
        print("ImL packaging:", e, file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
