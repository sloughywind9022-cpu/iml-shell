# ImL Shell — Major Update guide

Development/release candidate preparation, **not a verified public release**. The target stack is Linux x86_64 Arch/CachyOS, Hyprland and a compatible Quickshell build (recipe baseline >=0.3.2). Other distributions, GPU/monitor combinations and exact ABI versions are not yet certified. Owner-managed hybrid sessions remain supported as a design goal, not a proven compatibility matrix.

## Start here
- [Install and configuration](major-update-install.md): development/test package, explicit root selection, settings, wallpaper and removal.
- [Architecture](major-update-architecture.md): boundaries and ownership.
- [Release notes](major-update-release-notes.md): implemented milestones and known limitations.
- [Release candidate evidence](release-candidate.md): final review, including outstanding gates.
- [VM acceptance](m5.2-vm-acceptance.md): clean install/runtime/uninstall, manual matrix.
- [Package preparation](m5.1-package-release.md): native build, provenance and metadata.
- [Legacy/local packaging](packaging.md), [settings](settings.md), [wallpaper library](wallpaper-library.md), [keybinding examples](keybindsetting.md).

## Development reference
[Hardware compatibility](hardware-compatibility.md) · [Capabilities](service-capabilities.md) · [Workspace projection](workspace-projection.md) · [Output mapping](output-mapping.md) · [Event sync](event-sync.md) · [M2 validation](m2-validation.md) · [Icon theme](icon-theme-foundation.md) · [UI primitives](ui-primitives.md) · [Surface layout](surface-layout.md) · [Interaction polish](interaction-polish.md) · [Profiling](performance-profiling.md) · [Feature freeze](release-freeze.md).

Historical milestone documents describe their stage of implementation. The latest guide and M5.2/M5.3 acceptance documents take precedence for release testing.
