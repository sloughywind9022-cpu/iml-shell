#!/usr/bin/env python3
from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
def read(f): return (root/f).read_text()
pack=set(runpy.run_path(str(root/'scripts/iml-package.py'))['runtime_files'](root))
for f in ['config/LayoutPolicy.js','surfaces/Dashboard/DashboardContent.qml','surfaces/ControlCenter/views/ControlCenterContent.qml']:
    assert root/f in pack
dash=read('surfaces/Dashboard/Dashboard.qml')
assert 'target: "dashboard"' in dash and 'WlrKeyboardFocus.OnDemand' in dash
assert 'visible: outputAvailable && (opened || fadingOut)' in dash
assert 'DashboardContent {' in dash and 'hideTimer.stop()' in dash
content=read('surfaces/Dashboard/DashboardContent.qml')
assert 'FocusScope {' in content and 'launcher.forceFocus()' in content
assert 'Keys.onEscapePressed: content.closeRequested()' in content
assert 'onAppLaunched: content.closeRequested()' in content and 'onEscaped: content.closeRequested()' in content
assert 'text: "Apps"' in content and 'text: "System"' in content
cc=read('surfaces/ControlCenter/ControlCenter.qml')
assert 'anchor.window: root.anchorWindow' in cc and 'LayoutPolicy.control' in cc
assert 'visible: !root.hasSubPopup || root.sidePopup' in cc
assert 'onBackRequested: root.activeSubPopup = ""' in cc
assert 'ControlCenterContent {' in cc and 'root.confirmAction()' in cc
assert 'root.runtime.powerActions?.reboot()' in cc and 'root.runtime.powerActions?.poweroff()' in cc
assert 'root.runtime.sessionManager?.logout()' in cc
qp=read('surfaces/ControlCenter/views/QuickPopup.qml')
assert 'maximumHeight' in qp and 'Flickable {' in qp and 'root.backRequested()' in qp
wp=read('surfaces/Wallpaper/WallpaperSelector.qml')
assert 'LayoutPolicy.wallpaper' in wp and 'LayoutPolicy.columns' in wp
assert 'root.targetMonitor' in wp and 'request(wallpaperDelegate.modelData, root.targetMonitor)' in wp
assert 'target: "wallpaper"' in wp and 'mask: Region {' in wp
bar=read('surfaces/TopBar/TopBar.qml')
assert 'leftSection.implicitWidth' in bar and 'ScrollBar.horizontal' in bar
assert 'onDashboardToggleRequested: root.dashboardToggleRequested()' in bar
assert 'LayoutPolicy.columns' in read('surfaces/Launcher/AppGrid.qml')
print("PASS: surface decomposition, responsive bounds, focus/back/hover and action routing contracts (static)")
