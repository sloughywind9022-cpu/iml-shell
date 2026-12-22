# M4.2 — Adaptive polling and comparable profiles

When the dashboard is hidden, periodic probes slow to CPU+frequency and memory 10s, temperature 30s, storage 60s, uptime 15s, network counters 5s. GPU periodic probes stop (one startup probe remains); reopening the resource panel requests a fresh GPU sample and restores 2s polling. CPU/memory 1s, temperature 2s, storage 10s, uptime/network 1s remain when their panels are in use. Compact Apps tab does not request resource polling. A running probe is allowed to finish without overlap; UI may briefly show cached values. IPC capabilities are cached snapshots, particularly GPU until resource panel is opened again. Chart history resets when hidden; media position tick runs only while media panel visible and playing. No changes to brightness/OSD, power, Bridge, compositor sync, wallpaper daemon, or notifications.

## Baseline vs optimized (same machine/session)
Collect the M4.1 baseline with the standalone profiler before applying M4.2. After applying and reloading the same shell, wait for warm-up (~15s). Compare 30–60s idle samples with all panels closed, then 30–60s Dashboard samples with resource panel visible. Keep wallpaper/output count, media playback, other shell (if hybrid), power profile and workload comparable. Use a fresh filename per run.

```sh
python3 scripts/iml-profile.py --root . --seconds 30 --label after-idle --output /tmp/iml-after-idle.json
python3 scripts/iml-profile.py --root . --seconds 30 --label after-dashboard --output /tmp/iml-after-dashboard.json
```

Auto discovery requires the explicit qs path and matching Wayland/Hyprland session; if not found, inspect the process list and pass --pid explicitly only for the ImL process, never Caelestia. The profiler reads Linux /proc only, no signals or IPC. Shell and matching custom wallpaper are separate groups. CPU is percentage of one core; reaped child CPU is separate (do not sum with independently measured child groups). RSS is not unique memory; PSS measured at endpoints where readable. Context switch rates are main-thread counters, not true wakeups; one-second descendant snapshots miss short-lived/ detached helpers. Do not claim wakeup, RAM or CPU improvements from static policy changes. True wakeup/energy attribution requires additional host tracing. GPU probe may wake hardware at startup and when resource panel is visible.

## Gates
Run node tests/poll_policy.test.js, python3 tests/profile_contract.py, python3 tests/m2_regression.py and earlier M3/M4.1 suites. Runtime: confirm real QML load, compare both reports, check fresh data after open, compact tab changes, rapid open/close, GPU unavailable cases, media seek/position, no stale network on disconnect, and OSD. No performance target is claimed without measurements.
