#!/usr/bin/env python3
from pathlib import Path
import runpy
root=Path(__file__).resolve().parents[1]
def read(f): return (root/f).read_text()
pack=set(runpy.run_path(str(root/'scripts/iml-package.py'))['runtime_files'](root))
assert root/'config/InteractionPolicy.js' in pack
grid=read('surfaces/Launcher/AppGrid.qml')
assert 'keyNavigationEnabled: false' in grid and 'root.activeFocus && root.currentIndex === index' in grid
assert 'InteractionPolicy.validIndex(index, root.count)' in grid and 'root.model[index]' in grid
assert 'if (!event.isAutoRepeat)' in grid and 'GridView.Contain' in grid
launcher=read('surfaces/Launcher/Launcher.qml')
assert 'Keys.onDownPressed: appGrid.focusFromSearch()' in launcher
assert 'onSearchFocusRequested: root.forceFocus()' in launcher and 'onEscapeRequested: root.escaped()' in launcher
dash=read('surfaces/Dashboard/Dashboard.qml')
assert 'enabled: root.opened' in dash and 'interval: 200' in dash
cc=read('surfaces/ControlCenter/ControlCenter.qml')
assert 'InteractionPolicy.canRequest' in cc and 'InteractionPolicy.canConfirm' in cc
confirm=cc.split('function confirmAction()',1)[1].split('onOpenedChanged:',1)[0]
assert confirm.index('root.cancelAction()') < confirm.index('root.executeAction(action)')
assert 'root.cancelAction()' in cc.split('function toggleSubPopup',1)[1].split('property string pendingAction',1)[0]
bar=read('surfaces/TopBar/TopBar.qml')
assert 'InteractionPolicy.shouldClose(root.controlPinned, rightHover.hovered, root.controlPopup.anyHovered)' in bar
print("PASS: interaction wiring and runtime packaging contract (static only)")
