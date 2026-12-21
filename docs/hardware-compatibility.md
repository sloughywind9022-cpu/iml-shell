# M1 hardware compatibility foundation

The shell discovers Linux capabilities at runtime; optional telemetry must not be treated as zero or as a mandatory dependency.

| Capability | Detection / fallback | Without capability |
| --- | --- | --- |
| Internal display brightness | Enumerate sysfs backlights, prefer raw then platform then firmware; retain current device while present | N/A; read-only if brightnessctl is absent; write failure shown if permissions deny it |
| GPU | Optional NVIDIA SMI; DRM sysfs vendor, busy percent, VRAM and hwmon when exposed | Independent metric N/A; no vendor utility required |
| CPU temperature | Optional lm-sensors JSON (Intel coretemp, AMD k10temp/zenpower, CPU thermal chips); CPU thermal zone fallback | N/A |
| CPU frequency | cpufreq policy current/average kHz, fallback /proc/cpuinfo MHz | N/A |
| CPU topology | lscpu and /proc/stat | Unknown physical core count rather than a guessed value |
| Power mode | powerprofilesctl list and active mode | Disable unsupported modes; cycle only offered modes |
| Battery | Existing UPower displayDevice, guarded if absent | No battery |
| Storage | Local mounted filesystems via df, exclude common temporary/read-only image FS | Empty list if no usable sample |

Optional runtime tools: brightnessctl (control), lm-sensors (temperature), NVIDIA SMI (NVIDIA telemetry), powerprofilesctl (profiles), lscpu (topology). No root access, extra package installation, or driver modification is performed by the probes. The shell still requires its existing Quickshell/Hyprland stack.

Scope: one GPU/backlight is selected for the existing Classic UI, not a full multi-device panel. A GPU name from DRM identifies its vendor/card only; Intel and other drivers may not expose utilization/VRAM. External DDC/CI displays, per-monitor brightness, and richer Intel GPU telemetry are not implemented yet. Backlight control depends on existing permissions.

## Validation

Run `node tests/hardware_probe.test.js` from the repository. This checks pure parsers against hardware-shaped fixtures, syntax of shell probes and read-only host execution. Node is a development/test dependency only.

Real session acceptance before merging:
- laptop with Intel or AMD internal backlight: slider, wheel, IPC keys, OSD and readback;
- desktop/no backlight/no battery: no enabled slider and no phantom battery;
- NVIDIA and AMD/Intel GPU: accurate available metrics and N/A when absent;
- missing power-profiles daemon or performance profile: no false active profile, no unsupported actions;
- missing sensors, multiple CPU cores, or unsupported cpufreq: fallback or N/A;
- verify dashboard/storage layout and existing shell controls on an actual Quickshell session.

No custom Bridge or Hyprpaper changes. The runtime test must be performed on a compatible Linux graphical session.
