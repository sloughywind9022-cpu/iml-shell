#!/usr/bin/env python3
from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
p=runpy.run_path(str(root/"scripts/iml-profile.py"))
a=dict(pid=100,start=1234,ticks=100,child_ticks=10,switches=20,rss_mib=10)
b=dict(a,ticks=100+p["HZ"],child_ticks=10+p["HZ"],switches=40,rss_mib=12)
d=p["delta"](a,b,2)
assert d["cpu_pct_one_core"]==50 and d["reaped_child_cpu_pct_one_core"]==50
assert d["main_thread_context_switches_per_s"]==10 and d["rss_mib"]==12
assert p["delta"](a,dict(b,start=1235),2) is None
assert p["delta"](a,dict(b,ticks=0),2) is None
assert p["delta"](a,b,0) is None
assert p["delta"](a,dict(b,switches=None),2)["main_thread_context_switches_per_s"] is None
assert p["children_of"]({1:{"ppid":0},2:{"ppid":1},3:{"ppid":2},4:{"ppid":0}},{1})=={2,3}
pack=set(runpy.run_path(str(root/"scripts/iml-package.py"))["runtime_files"](root))
assert root/"scripts/iml-profile.py" in pack and root/"config/PollPolicy.js" in pack
def read(f): return (root/f).read_text()
for kind,proc in [("CPU","readCpu"),("Memory","readMemory"),("GPU","readGpu"),("Temperature","readTemperature"),("Storage","readStorage"),("Uptime","reader")]:
    s=read(f"services/System/{kind}.qml")
    assert 'running: service.pollInterval > 0' in s
    assert f'PollPolicy.shouldRefresh(service.foreground, service.{proc}.running)' in s
    assert f'if (!service.{proc}.running)' in s
for service in ("ResourcePanel","NetworkPanel"):
    assert 'running: root.samplingActive && root.visible' in read(f"surfaces/Dashboard/{service}.qml")
assert 'resourcesActive: root.hasScreen && dashboard.resourcesActive' in read("shell.qml")
assert 'PollPolicy.resources(opened, layout.compact, dashboardContent.showResources)' in read("surfaces/Dashboard/Dashboard.qml")
assert 'running: service.foreground && service.activePlayer !== null' in read("services/Media/Media.qml")
assert 'PollPolicy.interval("network", service.foreground)' in read("services/Network/Network.qml")
print("PASS: profile math, PID identity, sampled descendants, policy wiring and package selection (fixtures only)")
