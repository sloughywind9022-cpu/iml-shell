# M4.3 — Regression gate and feature freeze

Freeze candidate after M4.2; not a released build. Stop expanding features until M5 gates close. Only bug fixes, compatibility, packaging, security, documentation and tests should enter the release candidate. Any source change requires a fresh static report and affected live checks again.

## Static gate (safe without runtime)
From the source root:
```sh
python3 tests/release_gate.py --report /tmp/iml-m43-static.json
python3 tests/release_gate.py --verify /tmp/iml-m43-static.json
```
Choose a fresh report path per capture. Exit 0 means all 14 top-level static suites (including the existing M2 nested 9-suite regression) passed and the selected source fingerprint remained stable; exit 1 means a failed suite, invalid evidence or source drift. Hardware fixtures use --static-only: shell syntax is checked, hardware probes are not invoked. Test subprocesses use a temporary HOME/XDG environment, no display/session bus settings, and no real power, reload or install calls. The existing standalone hardware test without --static-only remains an optional read-only host smoke test (may query/wake GPU).

The report contains timestamp, suite stdout/stderr and durations, selected source file hashes and a stable aggregate fingerprint. Source selection matches the package source set plus known unbundled session/Bridge source when present; private wallpaper library, settings and caches are excluded. This is not a signature or full system snapshot. A changed fingerprint invalidates the comparison; verify does not rerun tests or prove runtime health. The real package source check is separately reported as a release blocker, not passed by synthetic packaging fixtures. Missing project LICENSE blocks release; the owner must select a project license and document third-party provenance, not assume one.

## Runtime / release checklist (owner and VM)
All entries below begin PENDING, including if static tests pass. Record environment, fresh logs, evidence path, PASS/FAIL/PENDING, and reproduction steps. Use docs/m2-validation.md and docs/performance-profiling.md for detailed procedures. Never run real shutdown/reboot as a static test.

| Gate | Acceptance evidence |
|---|---|
| Fresh QML load/reload | Fresh configuration-loaded log, no type/import errors, reload recovery |
| Lifecycle/coexistence | One owned ImL, Caelestia/stock daemon untouched, stale locks/rollback handled |
| Hardware/OSD | Actual GPU/CPU/storage/battery/brightness/audio states, unavailable device fallback and external-key updates |
| Compositor | Workspaces, focus, two outputs, hotplug, absent screen and restore |
| Dashboard/Control Center | Compact and desktop layout, keyboard selection, escape, focus, hover, popup bridge, rapid reopen |
| Power confirmation | Fake or disposable VM transport: cancel, busy, double confirm, sleep/logout paths; never infer host shutdown success |
| Media/notifications | Seek/position and paused state; external notification daemon coexistence |
| Wallpaper | Real native helper/daemon private socket handshake, restoration, backend absence/failure and no stock daemon disruption |
| Profiling | Comparable baseline and optimized idle/interaction reports; no claimed savings without evidence |
| Native build/clean VM | Real custom daemon and helper compile, package contents, clean install/uninstall and rollback |
| Licensing/provenance | Owner-selected project LICENSE, dependencies, bundled artwork/daemon and other source attribution review |
| Documentation | Clean-checkout instructions, supported stack, dependencies, optional Bridge and known limitations |

Existing release risks: project-wide license may be absent; real native source/ABI and package not yet independently verified; runtime gates deferred; known hybrid Bridge duplication/port contention and external notification bus ownership may recur. Do not change Bridge/session scope automatically. No open severe regression can be certified until runtime gate evidence is reviewed. Release blockers and high-severity bugs must be resolved before public release. M5.1 package/install, M5.2 clean VM acceptance, M5.3 RC documentation and final release approval follow the static feature freeze.

## Deferred commands
Only when owner explicitly starts testing:
```sh
python3 tests/runtime_gate.py --log /path/to/fresh-iml.log
python3 scripts/iml-package.py check
```
The live gate is not a full VM acceptance suite. Its return code 2 indicates pending evidence, not successful runtime. No package build or installation is performed by the freeze gate.
