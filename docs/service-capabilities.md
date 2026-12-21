# M1.4 — Service readiness and degraded states

- `bash scripts/iml-ctl --dry-run shell capabilities`: validate IPC routing.
- After runtime testing is authorized, `bash scripts/iml-ctl shell capabilities`: read the current JSON snapshot; no extra probes or mutations.
- A false capability can mean initializing, missing hardware/backend, or unavailable data; it does not imply zero utilization.
- Network counters require two valid samples on the active interface. Invalid samples and interface changes reset the rate. Ethernet takes priority.
- Notification ownership is a best-effort read-only session-bus PID query using optional `busctl`. States: `iml`, `external`, `unknown`. The existing Quickshell registration/retry behavior remains unchanged. No daemon is stopped. If busctl is missing or cannot query, state is unknown.
- Required QML modules are unchanged. This is not a promise that a Quickshell build without those modules can load the configuration.

Static/mocked checks:
```sh
node tests/service_capabilities.test.js
node tests/hardware_probe.test.js
node tests/settings_schema.test.js
python3 tests/ipc_contract.py
```

Deferred runtime checks: start/reload configuration in VM and hybrid session; test absent NetworkManager/PipeWire/BlueZ, disabled/hardware-blocked Wi-Fi and hardware plug/unplug, offline and idle network, interface switch, notification ownership external/ImL/unknown, and unchanged wallpaper/bridge behavior.
