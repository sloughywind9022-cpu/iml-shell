#!/usr/bin/env python3
"""Contract checks with synthetic daemon and ELF files; no binaries executed."""
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("iml_package",ROOT/"scripts/iml-package.py")
p = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p)

def put(path, data=b"fixture", mode=0o644):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    path.chmod(mode)

with tempfile.TemporaryDirectory(prefix="iml-pkg-test-") as tmp:
    tmp = Path(tmp)
    root = tmp / "source"
    # Use actual shell implementation and IPC source, plus a mock daemon.
    for d in ("config","core","services","surfaces","scripts","docs","packaging"):
        shutil.copytree(ROOT/d, root/d, ignore=shutil.ignore_patterns("build","__pycache__"))
    shutil.copyfile(ROOT/"shell.qml",root/"shell.qml")
    daemon = root / p.DAEMON
    put(daemon/"CMakeLists.txt",b"project(fixture)")
    put(daemon/"VERSION",b"0.8.5")
    put(daemon/"LICENSE",b"fixture license")
    put(daemon/"systemd/hyprpaper.service.in",b"fixture template")
    put(daemon/"protocols/wlr-layer-shell-unstable-v1.xml",b"<protocol/>")
    put(daemon/"private-copy.txt",b"must not be archived")
    xml=(root/p.IPC/"protocol/hyprpaper_core.xml").read_bytes()
    put(daemon/"protocols/hyprpaper_core.xml",xml)
    put(daemon/"src/IPC.cpp",b'// .iml-hyprpaper.sock')
    put(daemon/"hyprpaper", b"\x7fELFfixture",0o755)
    put(daemon/"build/unwanted.cpp")
    put(root/p.IPC/"helper/hyprpaper-ipc",b"\x7fELFold",0o755)
    put(root/"config/settings.json",b'{"private":true}')
    put(root/"assets/wallpapers/private.png")
    put(root/"android-bridge/iml-bridge.py")
    put(root/"system/systemd/hyprpaper.service")
    put(root/"wallpaper/hyprpaper.conf")
    p.check(root)
    a,b = tmp/"a",tmp/"b"
    p.snapshot(root,a); p.snapshot(root,b)
    archive = next(a.glob("*.tar.gz"))
    digest=hashlib.sha256(archive.read_bytes()).hexdigest()
    assert archive.read_bytes()==next(b.glob("*.tar.gz")).read_bytes()
    recipe=(a/"PKGBUILD").read_text()
    assert archive.name in recipe and digest in recipe
    assert "@SOURCE@" not in recipe and "@SHA256@" not in recipe
    subprocess.run(["bash","-n",str(a/"PKGBUILD")],check=True)
    with tarfile.open(archive) as tar:
        names=set(tar.getnames())
        assert "iml-shell-source/"+str(p.DAEMON/"src/IPC.cpp") in names
        assert "iml-shell-source/"+str(p.IPC/"generated/hyprpaper_core-client.cpp") in names
        for unwanted in ("config/settings.json","assets/wallpapers/private.png","android-bridge/iml-bridge.py",
                         "system/systemd/hyprpaper.service","wallpaper/hyprpaper.conf",
                         str(p.DAEMON/"hyprpaper"),str(p.DAEMON/"build/unwanted.cpp"),str(p.DAEMON/"private-copy.txt"),str(p.IPC/"helper/hyprpaper-ipc")):
            assert "iml-shell-source/"+unwanted not in names,unwanted
    print("PASS: deterministic archive, exact checksum, private files and prebuilt binaries excluded")
    # Mock CMake: prove source-writing protocol generators can touch only copied build inputs.
    copied=tmp/"mock-build"
    seen=[]
    def fake_cmake(args,check,env):
        assert args[0]=="cmake" and check and env["GIT_CEILING_DIRECTORIES"]==str(copied)
        if "-S" in args:
            source=Path(args[args.index("-S")+1])
            assert source.is_relative_to(copied/"source") and source.is_dir()
            seen.append(source)
            put(source/"generated-during-build.cpp",b"fixture")
        else:
            directory=Path(args[args.index("--build")+1])
            target=args[args.index("--target")+1]
            put(directory/target,b"\x7fELFfixture",0o755)
        return subprocess.CompletedProcess(args,0)
    with patch.object(p.subprocess,"run",side_effect=fake_cmake):
        p.build(root,copied)
    assert len(seen)==2
    assert not (root/p.IPC/"generated-during-build.cpp").exists()
    assert not (daemon/"generated-during-build.cpp").exists()
    print("PASS: isolated native source copies (mock CMake, no real compile)")

    build=tmp/"build"
    put(build/"helper/hyprpaper-ipc",b"\x7fELFhelper",0o755)
    put(build/"daemon/hyprpaper",b"\x7fELFdaemon",0o755)
    stage=tmp/"stage"
    p.stage(root,build,stage)
    assert (stage/"usr/lib/iml-shell/iml-hyprpaper").read_bytes()==b"\x7fELFdaemon"
    assert (stage/"usr/lib/iml-shell/hyprpaper-ipc").read_bytes()==b"\x7fELFhelper"
    for cmd in p.CLI:
        target=stage/"usr/bin"/cmd
        assert target.is_symlink() and target.resolve().is_file()
        assert target.resolve().stat().st_mode&0o111
    result=subprocess.run([str(stage/"usr/bin/iml-ctl"),"--dry-run","shell","capabilities"],capture_output=True,text=True,check=True)
    assert result.stdout.strip()=="shell capabilities"
    for forbidden in ("usr/bin/hyprpaper","usr/lib/systemd","etc","home","usr/share/iml-shell/config/settings.json",
                      "usr/share/iml-shell/services/Wallpaper/IPC/helper/hyprpaper-ipc","usr/bin/iml-session"):
        assert not (stage/forbidden).exists(),forbidden
    print("PASS: isolated stage, CLI symlinks, custom executable names, no stock/session/user paths")
    def rejects(fn):
        try: fn()
        except ValueError: return
        raise AssertionError("Expected rejection")
    p.audit_stage(root,stage)
    target=stage/"usr/share/iml-shell/shell.qml"
    target.chmod(0o755)
    rejects(lambda:p.audit_stage(root,stage))
    target.chmod(0o644)
    old=target.read_bytes()
    target.write_bytes(b"corrupt")
    rejects(lambda:p.audit_stage(root,stage))
    target.write_bytes(old)
    link=stage/"usr/bin/iml-ctl"
    link.unlink(); link.symlink_to("/usr/bin/qs")
    rejects(lambda:p.audit_stage(root,stage))
    link.unlink(); link.symlink_to("../share/iml-shell/scripts/iml-ctl")
    put(stage/"usr/bin/hyprpaper")
    rejects(lambda:p.audit_stage(root,stage))
    (stage/"usr/bin/hyprpaper").unlink()
    (stage/"usr/lib/iml-shell/hyprpaper-ipc").unlink()
    rejects(lambda:p.audit_stage(root,stage))
    put(stage/"usr/lib/iml-shell/hyprpaper-ipc",b"\x7fELFhelper",0o755)
    p.audit_stage(root,stage)
    print("PASS: staged tamper, mode, symlink, missing file and stock-path rejection")
    blocked=tmp/"blocked"
    rejects(lambda:p.snapshot(root,blocked,release=True))
    assert not blocked.exists()
    put(root/"LICENSE",b"synthetic owner license")
    put(root/"docs/third-party-notices.md",b"synthetic owner review")
    meta=root/"packaging/release-metadata.json"
    values={"pkgver":"0.1.0","pkgrel":2,"project_license":"MIT","provenance_reviewed":False}
    put(meta,json.dumps(values).encode())
    rejects(lambda:p.snapshot(root,blocked,release=True))
    values["provenance_reviewed"]=True
    values["pkgver"]="1;touch /tmp/unsafe"
    put(meta,json.dumps(values).encode())
    rejects(lambda:p.snapshot(root,blocked,release=True))
    values["pkgver"]="0.1.0"
    put(meta,json.dumps(values).encode())
    release=tmp/"release"
    p.snapshot(root,release,release=True)
    recipe=(release/"PKGBUILD").read_text()
    assert "pkgrel=2" in recipe and "_iml_release=1" in recipe and "license=('BSD-3-Clause' 'MIT')" in recipe
    assert not any(token in recipe for token in ("@PKGVER@","@PKGREL@","@LICENSE@","@RELEASE@"))
    subprocess.run(["bash","-n",str(release/"PKGBUILD")],check=True)
    p.stage(root,build,tmp/"release-stage",release=True)
    assert (tmp/"release-stage/usr/share/licenses/iml-shell/ImL-LICENSE").is_file()
    assert (tmp/"release-stage/usr/share/licenses/iml-shell/third-party-notices.md").is_file()
    print("PASS: owner metadata gate, unsafe version rejection and licensed release candidate fixture")

    try:
        p.stage(root,build,stage)
        raise AssertionError("non-empty destination accepted")
    except ValueError: pass
    put(daemon/"protocols/hyprpaper_core.xml",b"<protocol/>")
    try:
        p.check(root)
        raise AssertionError("mismatched protocol accepted")
    except ValueError: pass
    put(daemon/"protocols/hyprpaper_core.xml",xml)
    (daemon/"src/IPC.cpp").unlink()
    try:
        p.check(root)
        raise AssertionError("missing private socket accepted")
    except ValueError: pass
    print("PASS: rejects nonempty destinations, mismatched XML and missing private socket")
print("PASS: M5.1 packaging contract (synthetic daemon; real compile/install not tested)")
