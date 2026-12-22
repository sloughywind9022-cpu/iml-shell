# Major Update — candidate release notes (unreleased)
No public version, tag, or published package is assigned here. Development PKGBUILD defaults remain provisional 0.1.0-1 until the owner supplies release metadata.

| Milestone | Implemented scope |
|---|---|
| M0 | Architecture baseline/audit and implementation plan |
| M1 | Hardware capability fallbacks, lifecycle ownership and root resolution, settings, IPC and local build groundwork |
| M2 | Workspace/window/output projection and compositor event/restore synchronization |
| M3 | ImL logo/icon system, themed primitives, responsive surfaces and system identity |
| M4 | Launcher keyboard focus, power confirmation, adaptive polling and regression freeze |
| M5.1 | Isolated native source build, audited package staging and release metadata checks |
| M5.2 | VM capture and comparison infrastructure; primary wallpaper library corrected to ~/Pictures/Wallpapers |
| M5.3 | Installation/architecture/release documentation and RC evidence review |

Static implementation gates have been exercised with fixture results. Real VM/live QML behavior, native compile/ABI, clean install/removal, hotplug, coexistence and benchmark improvement have not been certified by this document. Release blockers: project LICENSE and owner-reviewed provenance/metadata (if not supplied), any failed native source/compile check, pending runtime evidence or severe open regressions. Known limitations include optional Bridge duplicate port contention in hybrid setup, external notification bus ownership, unavailable device data, and unsupported external display brightness. Treat optional hardware and other distributions as unverified; do not claim measured RAM/CPU improvements until benchmarked.

See [RC gate](release-candidate.md) for acceptance criteria. After freeze, restrict changes to bug fixes, compatibility, packaging, security, documentation and tests; rerun affected evidence against the new source fingerprint.
