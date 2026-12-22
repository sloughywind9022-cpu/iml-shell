#!/usr/bin/env python3
"""Static M3.1 contract. No QML engine or compositor invoked."""
from pathlib import Path
import re
import runpy
import xml.etree.ElementTree as ET
root = Path(__file__).resolve().parents[1]
assets = root / "assets/icons"
policy = (root/"config/IconPolicy.js").read_text()
import json
names = json.loads(re.search(r"var names = (\[.*?\]);", policy).group(1))
assert len(names) == len(set(names)) == 69
package = runpy.run_path(str(root/"scripts/iml-package.py"))
packaged = set(package["runtime_files"](root))
ns = "{http://www.w3.org/2000/svg}"
for name in names:
    asset = assets / (name+".svg")
    e = ET.parse(asset).getroot()
    assert e.tag == ns+"svg"
    assert e.get("viewBox") == "0 0 32 32"
    assert e.get("width") == e.get("height") == "32"
    assert asset in packaged
    assert all(el.tag in {ns+t for t in ("svg","g","rect","circle","path")} for el in e.iter())
    assert not any("href" in a for el in e.iter() for a in el.attrib)
for f in ("ImLIcon.qml","ImLIconLabel.qml","IconPolicy.js"):
    assert root/"config"/f in packaged
component = (root/"config/ImLIcon.qml").read_text()
assert 'IconPolicy.resolve(root.name)' in component and 'source: glyph' in component and 'colorizationColor: root.color' in component
assert 'visible: glyph.status === Image.Error' in component
used = 0
for folder in ("surfaces","services"):
    for f in (root/folder).rglob("*.qml"):
        text = f.read_text()
        assert not re.search(r"[\ue000-\uf8ff\U000f0000-\U000ffffd]",text), f
        for name in re.findall(r'(?:name|iconName):\s*"([a-z0-9-]+)"',text):
            if "ImLIcon" in text and name in names:
                used += 1
        if "ImLIcon" in text:
            assert re.search(r'import "[^"]*/config"',text),f
actions=(root/"surfaces/ControlCenter/views/QuickActions.qml").read_text()
assert re.findall(r'action: "([^"]+)"',actions)==["suspend","logout","reboot","poweroff"]
assert 'Accessible.name: modelData.label' in actions and 'ToolTip.text: modelData.label' in actions
assert 'onClicked: actionsRoot.actionRequested(modelData.action)' in actions
assert 'onClicked: actionsRoot.actionConfirmed()' in actions and 'onClicked: actionsRoot.actionCancelled()' in actions
assert 'columns: 2' not in actions
center=(root/"surfaces/ControlCenter/ControlCenter.qml").read_text()
assert 'if (action === "reboot" || action === "poweroff")' in center
assert 'WheelHandler' in (root/"surfaces/ControlCenter/controls/AudioControl.qml").read_text()
assert used >= 15
print("PASS: 69 packaged SVGs, shared icon components, no private-use glyphs in surfaces/services, 4 power actions and confirmation contract (static)")
