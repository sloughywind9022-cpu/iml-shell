# M3.1 — Icon and theme foundation
Baseline: GitHub main 0d57f22 (Icon 'o plenty); 67 approved SVG assets already under assets/icons.
- Theme palette unchanged. Shared dimension/motion tokens introduced in config/Theme.qml.
- ImLIcon uses icon allowlist, SVG alpha mask with theme tint, and info/error fallback; ImLIconLabel pairs glyph and readable label.
- Native launcher app icons, tray icons and the ImL brand image retain their original sources.
- Battery rounds percentage to nearest 20 (0/20/40/60/80/100). Actual Charging state overrides; plugged in / Fully charged does not imply charging.
- Audio, network, Bluetooth and battery bindings are presentation only; no service/IPC/lifecycle changes.
- Quick Actions: single row, 4 backed actions, tooltip and keyboard focus. Existing reboot/shutdown confirmation remains. Lock SVG available, no lock backend route added.
- Wi-Fi list uses opacity for signal strength; no new strength assets. Normal text/status values stay intact.
- Static: node tests/icon_policy.test.js; python3 tests/icon_contract.py; python3 tests/m2_regression.py; python3 tests/logo_contract.py.
- VM runtime gate: verify QML import/load, tint and contrast at 18/24/32 px; close/hover/keyboard and existing confirmations (cancel before destructive actions), mixed DPI, low battery simulation, device-unavailable, launcher/tray icons, OSD and no effect warnings. Check shader/resource cost under normal load. No automated power actions or shell reload.
