# M3.2 — Shared UI primitives
Baseline main 0268623, after M3.1 tint fix and Keep Awake coffee assets.
- ImLTile owns icon/label, hover, press, scale, selected/emphasized styling and left/right signal routing. Service actions remain in each tile wrapper; unavailable primary action does not block right-click popup.
- ImLSlider owns the existing track/handle styles and value animation. Individual controls retain moved callbacks, wheel step and clamping; built-in wheel handling disabled to avoid duplicate wheel action. Header RowLayout aligns percentage to the right.
- ImLToggle is externally controlled; clicking emits a request rather than mutating the checked binding. Network/Bluetooth keep PopupToggle compatibility wrapper; Battery uses the same switch with optional check glyph. Coffee remains intact.
- ImLListRow shares selection/hover colors across audio/network/Bluetooth. Existing device action callbacks are unchanged.
- No changes to surface anchors, session/IPC, services or package lifecycle. No new dependencies. M3.3 handles larger surface decomposition and focus/layout tuning.
- Tests: python3 tests/ui_primitives_contract.py; node tests/icon_policy.test.js; python3 tests/icon_contract.py; python3 tests/m2_regression.py; python3 tests/logo_contract.py.
- Runtime pending: hover/press animation, slider wheel once per step, unavailable hardware, tile right-click, toggle confirmation/state sync, list device actions, live QML import.
