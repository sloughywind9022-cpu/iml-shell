# M1.5 — Local packaging and wallpaper provisioning

This is a development build/staging recipe, not final release packaging (M5).
No install hooks; no session activation; no system or user files modified.

## Source layout

- `iml hyprpaper modified/iml-hyprpaper/`: custom daemon source (VERSION, LICENSE, CMakeLists, protocol, src).
- `services/Wallpaper/IPC/`: independent helper CMake target using the checked-in Hyprwire client generated bindings and protocol v2. Legacy Wayland bindings and server bindings are not linked.
- Prebuilt binaries are ignored. Source snapshot validates the private socket marker and XML matching. It does not prove ABI/handshake compatibility.
- Build uses C++23, CMake/Ninja, pkg-config, and daemon-declared dependencies. Versions and actual library ABI need verification on the target. hyprwire must provide hyprwire-scanner; build errors are blockers, not a reason to fall back to stock Hyprpaper.

## Commands from repository root (no runtime)
```sh
python3 scripts/iml-package.py check
python3 tests/packaging_contract.py
python3 scripts/iml-package.py snapshot --output build/m1.5-pkg
cd build/m1.5-pkg
makepkg --verifysource
makepkg -C
```

The final command compiles and creates a package but does not install it.
Run it only with dependencies already present. No `-s`, `-i`, sudo or pacman install. For a repeat snapshot choose a fresh empty directory; for a repeat build use a clean makepkg build tree.
The output PKGBUILD contains the SHA-256 of the local archive; the tracked PKGBUILD is a template, not directly runnable. The development version 0.1.0-1 is provisional.

## Ownership

Package-owned QML: /usr/share/iml-shell. CLI links: /usr/bin/iml-{ctl,reload,diagnostics,safemode}. Native tools: /usr/lib/iml-shell/{iml-hyprpaper,hyprpaper-ipc}. The nested upstream install rule is deliberately not invoked. No stock hyprpaper paths, services, desktop entries, or automatic startup are installed.
Developer checkout continues to use ~/.local/bin/iml-hyprpaper and helper relative to the actual Quickshell root. The packaged root uses its own compiled tools. Explicit IML_SHELL_DIR=/usr/share/iml-shell selects the installed checkout for CLI; existing local config takes precedence by default.
Settings, wallpapers and state remain user data. Personal wallpaper libraries and .env files are excluded.
For the existing Android Bridge, provision the reviewed android-bridge/iml-bridge.py separately at ~/.local/bin/iml-bridge.py only by owner choice. It uses Python and playerctl, exposes network endpoints and should be used on a trusted network. Existing startup behavior is unchanged; package does not copy or launch it. Existing session script is not exposed by the package, since hybrid behavior is owner-managed.

## Gates

Static fixture checks exercise snapshot hash, source selection, package stage, executable naming, and stock path exclusions without starting any binary. The real custom source and native toolchain must compile successfully on CachyOS/Arch. Check package contents before any installation. Project-wide licensing/provenance and final versioning remain M5 blockers if missing. Runtime deferred: Quickshell config load, backend handshake, missing backend, wallpaper restore, coexisting stock daemon, VM installation and rollback.
