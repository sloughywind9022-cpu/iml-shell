<div align="center">
  <img src="assets/images/iml-logo.png" width="160" alt="ImL Shell Logo">

  <h1>ImL Shell</h1>

  <p><strong>Immortal Lord Shell</strong></p>
  <p>An independent, modular, all-in-one desktop shell for Hyprland.</p>

  <img src="https://img.shields.io/badge/version-v0.9444--prerelease-FF786E">
  <img src="https://img.shields.io/badge/Framework-Quickshell-blue">
  <img src="https://img.shields.io/badge/Platform-Wayland-4799E6">
  <img src="https://img.shields.io/badge/Status-Active_Development-orange">
</div>

---

## Overview

ImL Shell is an independent desktop shell built with Quickshell,
Qt/QML and Hyprland, designed to provide an integrated desktop
experience through a modular and maintainable architecture.

The project aims to combine desktop controls, system monitoring,
application launching, media management and wallpaper management
into a unified environment.

ImL Shell is currently in active prerelease development.
Standalone operation has been demonstrated on Arch Linux,
but full release acceptance is still in progress.

## Features

- Dynamic workspace bar and window tracking
- Integrated dashboard and application launcher
- CPU, GPU, memory and storage monitoring
- Network, Bluetooth, audio and brightness controls
- Battery monitoring and power profile management
- Notification center and media controls
- Volume, brightness and microphone OSD
- Custom SVG icon system and shared UI components
- Responsive layouts and adaptive polling
- Capability-based hardware detection
- Custom wallpaper backend and private IPC
- Optional Android companion application

## Architecture

```text
ImL Shell
├── Core
├── Configuration
├── Shared UI Components
├── Desktop Surfaces
├── System Services
├── Hyprland Integration
├── Wallpaper Backend
├── IPC and Lifecycle Management
└── Packaging and Validation
```

Hardware-specific capabilities are detected dynamically.
Unavailable sensors and unsupported devices should degrade
gracefully instead of preventing the shell from operating.

## Wallpaper Backend

ImL Shell includes a customized Hyprpaper implementation:

- Dedicated iml-hyprpaper executable
- Private IPC protocol
- Wallpaper selection and monitor assignment
- Persistent wallpaper state and restoration
- Independent backend lifecycle management

The default wallpaper library is:

```text
~/Pictures/Wallpapers/
```

Stock Hyprpaper is not a substitute for the custom backend.

## Android Companion

ImL Shell has a separate Android companion application.

[Android Bridge for ImL Shell](https://github.com/sloughywind9022-cpu/android-bridge-app-for-iml-shell)

The companion application and desktop bridge are optional
components of the ImL ecosystem.

## Compatibility

| Environment | Status |
|---|---|
| CachyOS | Developer environment |
| Arch Linux x86_64 | Standalone VM smoke test passed |
| QEMU/KVM with VirtIO GPU and VirGL | Tested |
| Other Linux distributions | Not yet verified |
| Other Wayland compositors | Not officially supported |

### Development stack

| Component | Version / Technology |
|---|---|
| Quickshell | 0.3.2 baseline |
| Hyprland | 0.57.2, Lua configuration |
| Qt | Qt 6 / QML |
| Hyprtoolkit | 0.8.0 tested in VM |
| Aquamarine | 0.16.0 tested in VM |
| Native backend | C++ |
| Packaging | Arch Linux PKGBUILD |

Compatibility with future upstream updates is not guaranteed.

### Virtual machines

Virtual machines may require a 3D-capable virtual GPU
for the native wallpaper backend.

For QEMU/KVM, VirtIO GPU with VirGL acceleration was used
successfully during initial Arch Linux testing.

### Hybrid sessions

ImL Shell does not require Caelestia Shell to operate.

Legacy hybrid development configurations remain available,
but running multiple desktop shells simultaneously is not
officially supported.

## Installation

ImL Shell currently provides a local development packaging workflow.

A full source checkout is required to build the customized native
wallpaper backend and IPC helper.

See the [installation guide](docs/major-update-install.md)
before building or installing the package.

After installing a local test package, launch ImL Shell from
an active Hyprland session:

```sh
env IML_SHELL_DIR=/usr/share/iml-shell iml-reload
```

Hyprland configuration and keybindings are managed separately.

## Development Roadmap

| Milestone | Scope | Status |
|---|---|---|
| M0 | Architecture Audit | Implemented |
| M1 | Independent Core | Implemented |
| M2 | Compositor Correctness | Implemented |
| M3 | Unified UI Architecture | Implemented |
| M4 | Feature Freeze and Stability | Implemented |
| M5 | Packaging and Release Preparation | Implemented |
| v1.0 | Stable Independent Release | Pending validation |

### Validation progress

- [x] Major Update implementation
- [x] Static regression gate: 14/14 suites at the tested revision
- [x] Native package build in Arch Linux VM
- [x] Standalone shell startup in Arch Linux VM
- [x] Custom wallpaper backend smoke test
- [x] Hyprland Lua integration smoke test
- [ ] Extended runtime and performance testing
- [ ] Multi-monitor and hardware compatibility validation
- [ ] Complete installation and removal acceptance
- [ ] License and provenance review
- [ ] Stable v1.0 release

## Documentation

- [Major Update Guide](docs/major-update-guide.md)
- [Architecture](docs/major-update-architecture.md)
- [Installation](docs/major-update-install.md)
- [Release Notes](docs/major-update-release-notes.md)
- [Hardware Compatibility](docs/hardware-compatibility.md)
- [Hyprland Keybindings](docs/keybindsetting.md)
- [VM Acceptance](docs/m5.2-vm-acceptance.md)
- [Release Candidate Validation](docs/release-candidate.md)

## Project Status

ImL Shell started on November 1, 2026, as a personal desktop
shell project.

It is independently developed as a non-commercial project
with a long-term development roadmap.

The current prerelease is intended for development and testing.
Breaking changes and compatibility issues may still occur.

## License

Project licensing and third-party provenance are pending
final review before the first stable public release.

Bundled third-party components retain their respective licenses.

---

<div align="center">

**ImL Shell — Immortal Lord Shell**

Built for independence.

</div>

