#!/usr/bin/env python3
"""Negative fixtures for freeze report and source selection, no live session."""
from pathlib import Path
import os
import runpy
import tempfile

root=Path(__file__).resolve().parents[1]
g=runpy.run_path(str(root/"tests/release_gate.py"))
old={"a":"1","b":"2"}
assert g["differences"](old,{"a":"1","b":"3","c":"4"})==["b","c"]
assert g["differences"](old,{"a":"1"})==["b"]
assert g["manifest_id"](old)==g["manifest_id"]({"b":"2","a":"1"})
r=dict(schema=1,kind="iml-static-freeze",static_pass=True,source_stable=True,
       source_sha256=old,source_id=g["manifest_id"](old),
       results=[dict(name=s[0],passed=True) for s in g["SUITES"]])
assert g["verify_report"](r,old)==[]
assert g["verify_report"](r,{"a":"2","b":"2"})==["a"]
for patch in ({"static_pass":False},{"source_stable":False},{"source_id":"bad"},
              {"results":[]},{"schema":2},{"kind":"wrong"}):
    try:
        g["verify_report"](dict(r,**patch),old)
    except ValueError: pass
    else: raise AssertionError("invalid report accepted: "+str(patch))
with tempfile.TemporaryDirectory() as d:
    p=Path(d)
    env=g["isolated_env"](p)
    for key in ("DISPLAY","WAYLAND_DISPLAY","HYPRLAND_INSTANCE_SIGNATURE","DBUS_SESSION_BUS_ADDRESS","NODE_OPTIONS","IML_SHELL_DIR"):
        assert key not in env
    assert env["HOME"]==str(p) and env["XDG_RUNTIME_DIR"]==str(p)
    failure=g["run_suite"](p,("missing","does-not-exist.py","python"),env)
    assert failure["passed"] is False
manifest=g["fingerprint"](root)
assert "shell.qml" in manifest and "tests/release_gate.py" in manifest
assert "config/PollPolicy.js" in manifest and "scripts/iml-profile.py" in manifest
assert "config/settings.json" not in manifest
assert not any(x.startswith("assets/wallpapers/") or "/__pycache__/" in x or x.startswith(".git/") for x in manifest)
print("PASS: freeze hash, changed/added/removed source, invalid reports, isolated env, missing suite and private-data exclusion")
