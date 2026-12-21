from pathlib import Path
import runpy
import struct
root = Path(__file__).resolve().parents[1]
asset = root / "assets/images/iml-logo.png"
with asset.open("rb") as f:
    header = f.read(24)
assert header[:8] == b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II", header[16:24]) == (1536, 1024)
left = (root/"surfaces/TopBar/LeftSection.qml").read_text()
bar = (root/"surfaces/TopBar/TopBar.qml").read_text()
shell = (root/"shell.qml").read_text()
assert 'source: "../../assets/images/iml-logo.png"' in left
assert 'onClicked: root.dashboardToggleRequested()' in left
assert 'onDashboardToggleRequested: root.dashboardToggleRequested()' in bar
assert "if (dashboard.opened) dashboard.closeDashboard()" in shell
assert "else dashboard.openDashboard()" in shell
package = runpy.run_path(str(root/"scripts/iml-package.py"))
assert asset in package["runtime_files"](root)
print("PASS: brand asset, local dashboard signal and package asset selection (static only)")
