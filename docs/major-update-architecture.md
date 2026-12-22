# ImL architecture after Major Update
This is a source-level overview, not runtime certification.

```text
shell.qml (selected-output panel / IPC surfaces)
  core/Shell.qml (shared services and settings)
    services/Hyprland/ (event sync, workspace/window/output projection)
    services/System/ (hardware probes and system identity)
    services/{Audio,Battery,Bluetooth,Network,Power,Media,Notifications}/
    services/Wallpaper/ (library, state, restore, backend config, apply)
    services/Bridge/ (legacy optional helper, owner-managed)
  surfaces/ (TopBar, Dashboard, Launcher, ControlCenter, MediaCenter, OSD, Wallpaper)
    config/ (Theme, shared icons/tiles/sliders, schema and pure JS policies)
  scripts/ (root resolution, IPC allowlist, lifecycle ownership, diagnostics, profiling)
  packaging/ + tests/ (source selection, staging, static/VM/RC acceptance)
```

- **State and composition:** shell.qml binds the selected live output; output/workspace/event policies separate compositor data projection from view logic. IPC routes are explicit, and services expose capability state. Settings schema rejects invalid values and does not rewrite unknown user files.
- **Presentation:** shared SVG icons and theme primitives, responsive layout, keyboard launcher, explicit destructive action confirmation. Hardware controls are guarded by capability state. Views do not replace the native backend.
- **Wallpaper:** primary ~/Pictures/Wallpapers and existing legacy library; manager filters saved assignments to connected outputs and existing paths. Native custom iml-hyprpaper and hyprpaper-ipc use the private Hyprwire socket/protocol v2. Source/ABI and restore/failure paths still need runtime validation.
- **Lifecycle:** explicit instance ownership, shared lifecycle lock; avoid broad process matching. Source and installed roots are selected explicitly when needed; no auto-install or system service activation.
- **Performance:** slow idle probes and foreground resource sampling, GPU periodic probe stopped while hidden, UI history reset on close. Runtime metrics and energy effects are not inferred from static cadence.
- **Isolation:** packaging selects source/assets and custom binaries; private settings, wallpaper libraries and optional Bridge executable stay outside package ownership. VM collector and RC review read evidence only.

For implementation details, consult the specific policy/service documents linked in [the guide](major-update-guide.md).
