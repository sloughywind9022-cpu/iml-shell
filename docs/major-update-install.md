# Install, configure and remove ImL Shell
## Requirements and scope
Use a clean Arch/CachyOS Hyprland VM first. The PKGBUILD template declares required runtime/build dependencies and optional device services; makepkg will report missing packages. Quickshell must provide the imported networking, audio, MPRIS, notification and compositor modules. Missing optional telemetry should degrade to N/A; missing required QML modules can prevent load. Native C++23 Hyprwire client/daemon compilation, actual ABI, and VM acceptance must be verified. No bundled display manager/session service is installed.

## Source checkout (test-only)
Use a full checkout with the customized daemon source, not just a copied shell.qml. Use the owner-approved local checkout location. To run static checks without compositor or hardware probing:
```fish
cd ~/.config/iml-shell
python3 tests/release_gate.py; and \
    python3 tests/wallpaper_library_contract.py; and \
    python3 tests/vm_acceptance_contract.py; and \
    python3 tests/rc_gate_contract.py
```
Developer checkout native tools have explicit paths: ~/.local/bin/iml-hyprpaper and services/Wallpaper/IPC/helper/hyprpaper-ipc under the checkout. Do not substitute stock hyprpaper. The packaged path is recommended for a clean VM test.

## Build a local test package (in disposable VM)
Take a snapshot, use an ordinary user, provide missing dependencies separately. This is not an official release; project license/provenance remain an owner decision.
```fish
set repo (pwd)
set out (mktemp -d "$HOME/iml-pkg.XXXXXX")
python3 scripts/iml-package.py check; and \
    python3 scripts/iml-package.py snapshot --output "$out"; and \
    cd "$out"; and makepkg --verifysource; and makepkg -C
cd "$repo"
```
If any step fails, stop and diagnose. Select the exact generated iml-shell package file (not a debug/split package or stale archive). Follow [VM acceptance](m5.2-vm-acceptance.md) for preinstall evidence. The following are manual VM-only commands, not automatic hooks:
```fish
set pkg /absolute/path/to/iml-shell-0.1.0-1-x86_64.pkg.tar.zst
pacman -Qip "$pkg"
pacman -Qlp "$pkg"
```
Review ownership and provenance before installation; no --overwrite or --nodeps:
```fish
sudo pacman -U "$pkg"
pacman -Qk iml-shell
env IML_SHELL_DIR=/usr/share/iml-shell iml-ctl --print-shell-dir
```
Run in the guest Hyprland session, with no other ImL checkout running against the same wallpaper socket:
```fish
env IML_SHELL_DIR=/usr/share/iml-shell iml-reload
env IML_SHELL_DIR=/usr/share/iml-shell iml-ctl dashboard open
env IML_SHELL_DIR=/usr/share/iml-shell iml-ctl shell capabilities
```
The explicit root matters: a user checkout normally takes priority in the resolver. Do not invoke legacy iml-session in hybrid mode. Existing compositor configuration, Caelestia, stock Hyprpaper and user files are not removed by the package.

## Configuration & data ownership
| Purpose | Location |
|---|---|
| Packaged runtime | /usr/share/iml-shell |
| Packaged native tools | /usr/lib/iml-shell |
| Settings | ${XDG_CONFIG_HOME:-$HOME/.config}/iml-shell/settings.json |
| Wallpaper discovery | ~/Pictures/Wallpapers (recursive) |
| Legacy wallpaper discovery | ${XDG_DATA_HOME:-$HOME/.local/share}/iml-shell/wallpapers if present |
| Wallpaper config | ${XDG_CONFIG_HOME:-$HOME/.config}/iml-shell/wallpaper/hyprpaper.conf |
| Wallpaper saved state | ${XDG_STATE_HOME:-$HOME/.local/state}/iml-shell/wallpaper/state.json |
| Shell reload log | ${XDG_STATE_HOME:-$HOME/.local/state}/iml-shell/shell.log |

Missing settings use defaults; see [settings schema](settings.md). Wallpaper scanning creates the primary directory if missing and does not move/delete legacy files. Existing absolute saved paths remain valid while those files remain discoverable. Copy images, reselect them and verify restore before deleting originals. Bridge provisioning remains optional and separate; do not expose it to untrusted networks or assume it is installed with the package.

## Troubleshooting
- Config load failure: inspect newest shell.log, do not trust a stale load-success entry. Missing config/qmldir has been flagged by static checks; real module loading is the gate.
- Wrong shell instance: use explicit IML_SHELL_DIR and --list-instances; don't kill arbitrary qs processes.
- Hardware N/A: verify device permissions and optional service availability; do not infer zero utilization.
- Wallpaper missing: check ~/Pictures/Wallpapers and rescan through selector; verify custom backend and private socket.
- Notification owner / bridge port conflict: existing external service may own the bus/port; no automatic stock-service seizure.
- Build failure: inspect actual CMake dependency/ABI error; do not bypass checksum or substitute a prebuilt unknown binary.

## Uninstall/rollback (guest only)
Capture evidence, stop only the owned package instance and its private wallpaper daemon as documented in M5.2, then manually use sudo pacman -R iml-shell. Do not remove user configuration, pictures or state, or stop stock services. Restore the VM snapshot for rollback.
