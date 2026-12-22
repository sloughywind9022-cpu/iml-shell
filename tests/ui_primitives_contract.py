#!/usr/bin/env python3
"""M3.2 static contracts, no live backend or Qt engine."""
from pathlib import Path
import re
import runpy
root=Path(__file__).resolve().parents[1]
def read(name): return (root/name).read_text()
packaged=set(runpy.run_path(str(root/'scripts/iml-package.py'))['runtime_files'](root))
for f in ('ImLTile.qml','ImLSlider.qml','ImLToggle.qml','ImLListRow.qml'):
    s=read('config/'+f)
    assert root/'config'/f in packaged
    assert 'runtime' not in s and 'Quickshell.Io' not in s and 'Process {' not in s
tile=read('config/ImLTile.qml')
assert 'Qt.LeftButton | Qt.RightButton' in tile
assert 'if (mouse.button === Qt.RightButton) tile.rightClicked()' in tile
assert 'else if (tile.primaryEnabled) tile.primaryClicked()' in tile
for name,action in [('NetworkControl','network.toggleWifi()'),('BluetoothControl','bluetooth.toggleBluetooth()'),('AudioTile','audio.toggleMute()'),('BatteryTile','inhibit.toggle(0)')]:
    s=read('surfaces/ControlCenter/tiles/'+name+'.qml')
    assert 'ImLTile {' in s and 'onPrimaryClicked: root.runtime.'+action in s
    assert 'primaryEnabled:' in s and 'iconName:' in s and 'label:' in s
    assert 'MouseArea {' not in s
battery=read('surfaces/ControlCenter/tiles/BatteryTile.qml')
assert 'root.inhibitActive ? "coffee-hot" : IconPolicy.batteryIcon' in battery
slider=read('config/ImLSlider.qml')
assert 'background: Rectangle {' in slider and 'handle: Rectangle {' in slider
assert 'wheelEnabled: false' in slider
for name,step,call in [('AudioControl','volumeStep','setVolume'),('BrightnessControl','brightnessStep','setBrightness')]:
    s=read('surfaces/ControlCenter/controls/'+name+'.qml')
    assert 'ImLSlider {' in s and 'RowLayout {' in s
    assert 'Layout.fillWidth: true' in s
    assert 'WheelHandler {' in s and step in s and s.count(call+'(')==2
    assert 'background: Rectangle {' not in s and 'handle: Rectangle {' not in s
toggle=read('config/ImLToggle.qml')
assert 'signal toggleRequested()' in toggle and 'onClicked: toggle.toggleRequested()' in toggle
assert not re.search(r'\bchecked\s*=',toggle)
assert 'ImLToggle {}' in read('surfaces/ControlCenter/views/popups/PopupToggle.qml')
popup=read('surfaces/ControlCenter/views/popups/BatteryPopup.qml')
assert 'ImLToggle {' in popup and 'onToggleRequested: root.runtime?.inhibit?.toggle()' in popup
assert '"coffee-hot" : "coffee-empty"' in popup
for name in ('AudioDeviceRow','NetworkPopup','BluetoothPopup'):
    assert 'ImLListRow {' in read('surfaces/ControlCenter/views/popups/'+name+'.qml')
assert 'connectNetwork(modelData)' in read('surfaces/ControlCenter/views/popups/NetworkPopup.qml')
bt=read('surfaces/ControlCenter/views/popups/BluetoothPopup.qml')
for call in ('modelData.disconnect()', 'modelData.connect()', 'modelData.forget()'):
    assert call in bt
assert 'onActivated: root.runtime?.audio.setDefaultSink(modelData)' in read('surfaces/ControlCenter/views/popups/AudioPopup.qml')
print('PASS: 4 backend-free primitives; 4 tiles, 2 sliders, controlled toggles, 3 device rows; preserved dispatch contracts (static)')
