#!/usr/bin/env python3
import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
ctl = root / "scripts/iml-ctl"
routes = {}
for alias, target in {
    "wallpaper": "wallpaper", "wp": "wallpaper",
    "dashboard": "dashboard", "dash": "dashboard", "launcher": "dashboard", "app": "dashboard",
    "control": "controlcenter", "cc": "controlcenter", "controlcenter": "controlcenter",
    "media": "mediacenter", "mediacenter": "mediacenter",
    "notifications": "notifications", "notif": "notifications",
}.items():
    for action in ("open", "close", "toggle"):
        routes[(alias, action)] = (target, action)
for action in ("volumeUp", "volumeDown", "volumeMute", "brightnessUp", "brightnessDown",
               "cyclePower", "mediaToggle", "mediaNext", "mediaPrevious", "mediaStop", "clearNotifs", "capabilities", "resync", "syncStatus"):
    routes[("shell", action)] = ("shell", action)
for action, method in {"play-pause": "mediaToggle", "next": "mediaNext",
                       "previous": "mediaPrevious", "stop": "mediaStop"}.items():
    routes[("media", action)] = ("shell", method)
routes[("power", "cycle")] = ("shell", "cyclePower")
routes[("powermenu", "cycle")] = ("shell", "cyclePower")
def invoke(*args, env=None):
    return subprocess.run(["bash", str(ctl), *args], env=env, capture_output=True, text=True, timeout=10)
for command, expected in routes.items():
    result = invoke("--dry-run", *command)
    assert result.returncode == 0 and tuple(result.stdout.split()) == expected, (command, result)
for command in [("powermenu", "open"), ("shell", "reboot"), ("media", "invalid"),
                ("dashboard", "open", "extra"), ("unknown",), ("reload",)]:
    result = invoke("--dry-run", *command)
    assert result.returncode == 2 and not result.stdout, (command, result)
# Stub the transport: no real QS or IPC calls.
with tempfile.TemporaryDirectory() as tmp:
    stub = Path(tmp) / "qs"
    stub.write_text("#!/usr/bin/env python3\nimport sys,json\nprint(json.dumps(sys.argv[1:]))\n")
    stub.chmod(0o755)
    env = dict(os.environ, PATH=tmp + os.pathsep + os.environ["PATH"], IML_SHELL_DIR=str(root))
    result = invoke("media", "stop", env=env)
    assert result.returncode == 0
    assert json.loads(result.stdout) == ["-p", str(root / "shell.qml"), "ipc", "call", "shell", "mediaStop"]
# Verify each CLI route maps to a declared QML method. Static scan, not QML compilation.
files = ["shell.qml", "surfaces/Dashboard/Dashboard.qml",
         "surfaces/Wallpaper/WallpaperSelector.qml", "services/Notifications/NotificationCenter.qml"]
declared = {}
for file in files:
    s = (root / file).read_text()
    for match in re.finditer(r'IpcHandler\s*\{\s*target:\s*"([^"]+)"', s):
        i = match.end()
        depth = 1
        while i < len(s) and depth:
            if s[i] == "{": depth += 1
            elif s[i] == "}": depth -= 1
            i += 1
        assert match.group(1) not in declared
        declared[match.group(1)] = set(re.findall(r"\bfunction\s+(\w+)\s*\(", s[match.end():i]))
for target, action in routes.values():
    assert action in declared.get(target, set()), (target, action)
for target, action in re.findall(r'iml_ipc\s*\.\.\s*"\s*(\w+)\s+(\w+)"', (root / "docs/keybindsetting.md").read_text()):
    assert (target, action) in routes, (target, action)
shell = (root/"shell.qml").read_text()
topbar = (root/"surfaces/TopBar/TopBar.qml").read_text()
assert len(re.findall(r"\bControlCenter\s*\{", shell + topbar)) == 1
assert "ipc call notifications" not in topbar
print(f"PASS: {len(routes)} supported routes, 6 rejected routes, mock transport, target declarations, keybind mappings, single ControlCenter")
