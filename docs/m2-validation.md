# M2.4 — Compositor regression & validation handoff

## Static gate — safe to run now

From ImL source root:
```sh
python3 tests/m2_regression.py
```

Optional evidence file (choose a fresh output name each run):
```sh
python3 tests/m2_regression.py --report build/m2.4-regression.json
```

The runner performs shell/Python syntax checks and eight static/fixture suites. It runs no real qs/Hyprland commands, no native build or install, starts no backend, and does not query the live compositor. Existing standalone hardware probe and runtime gate are deliberately excluded because they can query the host/live session. JSON report contains the actual suite outputs and selected contract file hashes; it is not a complete repository fingerprint.

New integration fixture covers startup with incomplete models, single/dual monitors, unique workspace IDs, named/special, occupied/empty, focus vs selected output, monitor unplug during stale compositor state, mixed event batch and phased refresh, workspace removal, all screens absent, replug and saved wallpaper candidates. Workspace dispatch now refuses targets when either focused or target monitor is missing from the live connected-output intersection; regular and special requests still require live runtime confirmation.

## Deferred runtime gate — do not execute until owner authorizes VM/local testing

| ID | Scenario | Expected result / evidence |
|---|---|---|
| R1 | Fresh startup and owner-triggered reload | No QML load failure; one ImL instance; Caelestia/stock backend untouched. Capture fresh log. |
| R2 | Numeric, renamed/named and special workspace | Correct label, focus, active, occupied and urgent; only supported named special toggles; no unintended workspace creation. |
| R3 | One monitor then two | One panel follows focused live output; dashboard, media, notifications, wallpaper selector target same output. |
| R4 | Move active window and workspace between outputs | Title follows actual mapping, no stale title or incorrect monitor. |
| R5 | Disconnect non-primary monitor in VM/controlled setup and reconnect | No invalid dispatch; panel fallback, wallpaper saved assignments preserved, restore only connected outputs. |
| R6 | Repeated rapid workspace changes, monitor events and manual resync | Normal focus/title updates remain responsive; no timer starvation or excessive refresh. Status counters reflect submission, not successful completion. |
| R7 | Config reload and compositor reconnect | Normal models recover or explicit resync works; no extra socket/process or infinite polling. |
| R8 | Backend absent/fails on one output, notification daemon external | Controlled error and remaining restore queue proceeds; no ownership seizure or stock daemon kill. |
| R9 | Package compile and isolated VM install | Build from actual custom source, check contents, test rollback separately; no false release claim. |

Commands for **later**, once runtime is authorized (choose actual fresh log path):
```sh
python3 tests/runtime_gate.py --log /path/to/fresh-iml.log
bash scripts/iml-ctl shell syncStatus
bash scripts/iml-ctl shell capabilities
bash scripts/iml-ctl shell resync
```

Record date, branch/commit or source hashes, Quickshell/Hyprland versions, monitor arrangement, PASS/FAIL/PENDING per ID, redacted relevant logs and reproduction. Do not count an unrun scenario as passed. Static milestone implementation can close independently; M2 runtime acceptance remains pending until evidence is collected.
