#!/usr/bin/env python3
"""Contract checks with synthetic daemon and ELF files; no binaries executed."""
import hashlib
import importlib.util
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile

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
                         str(p.DAEMON/"hyprpaper"),str(p.DAEMON/"build/unwanted.cpp"),str(p.IPC/"helper/hyprpaper-ipc")):
            assert "iml-shell-source/"+unwanted not in names,unwanted
    print("PASS: deterministic archive, exact checksum, private files and prebuilt binaries excluded")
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
print("PASS: M1.5 packaging contract (synthetic daemon; real compile not tested)")
