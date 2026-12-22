# IMMORTAL-SHELL: v0.9444-prerelease

This project should be able to run normally after v1.0
For now this just a concept, can only run local and some of its services might not run normally

## ImL Shell

An experimental desktop shell built with Quickshell and Hyprland, aiming to become an independent, all-in-one desktop environment.

## android application

Visit [the Android bridge app](https://github.com/sloughywind9022-cpu/android-bridge-app-for-iml-shell).

## Development Status

> **Pre-1.0 — Active development**

ImL Shell currently operates in a transitional hybrid environment while its independent core, services, configuration system, and packaging infrastructure are being developed.

### Hybrid Environment

Parts of the current development environment still rely on an existing Caelestia-based setup.

The ImL session launcher intentionally stops conflicting Caelestia processes when switching sessions. This is a temporary compatibility measure, not intended behavior for the independent release.

Running both shells simultaneously is not officially supported.

### Hardware Compatibility

Hardware detection is transitioning toward a capability-based architecture rather than relying on developer-specific hardware configurations.

Unsupported or unavailable capabilities should degrade gracefully without preventing the shell from operating.

Testing is currently limited primarily to the developer's system.

### Roadmap

- M0 — Architecture Audit
- M1 — Independent Core
- M2 — Compositor Correctness
- M3 — Unified UI Architecture
- M4 — Feature Freeze & Stability
- M5 — Independent Release

The goal of v1.0 is to provide a reproducible, independently installable shell without relying on another desktop shell.

### Compatibility Notice

Expect incomplete features, hardware-specific issues, breaking changes, and manual configuration requirements until the first stable release.

Build with:
quickshell: 0.3.2
hyprland.lua : 0.57.2-1
