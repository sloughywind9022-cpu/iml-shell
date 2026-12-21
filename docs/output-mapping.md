# M2.2 — Monitor and toplevel mapping

## Output policy
One TopBar, one set of overlay surfaces and one copy of existing IPC handlers. The panel follows the focused Hyprland monitor when it resolves to a live Quickshell screen; otherwise choose a deterministic connected screen by output name, preferring known compositor outputs. If none exists, hide the panel and overlays. Media, dashboard, wallpaper selector and notification center inherit the same target. Control Center and OSD remain anchored to the panel; on screen changes close the Control Center (including pending confirmation) and hide the OSD. No per-monitor shell replication.

The monitor service exposes raw compositor models and connected output names (intersection of live compositor monitors and Quickshell screens). Window title is derived from the global active Wayland toplevel matched to its Hyprland workspace/window through handle identity, rejecting inconsistent monitor or workspace data. If no Hyprland mapping exists yet, a Wayland-only title is allowed only on the focused screen listed by the handle; workspace/address remain unknown. No stale title from another output. No polling or additional socket.

## Workspace
M2.1 ordering and wheel policy retained. Named special toggle supports existing named special workspaces attached to the focused monitor, with a restricted safe selector, choosing legacy/Lua dispatch mode using Quickshell. Unnamed/default special and ambiguous names remain informational; remote special selection does not implicitly move it. Dispatch is a request, not a confirmed transition.

## Wallpaper
Use actual selected/explicit connected monitor; no eDP-1 or hardcoded image fallback. Wallpaper UI displays only that monitor's assignment. Reject disconnected targets before apply/start/retry/success; no write to persisted history on a failed request. Restore once per connected output/session, preserve saved assignments for absent outputs, and schedule restore on replug. A failed/removed output does not abort the remaining restore queue. Reconnection is identified by output name, not physical EDID identity. Existing native daemon, IPC protocol, process ownership and Bridge remain unchanged. Explicit generateConfig uses valid saved assignments only and avoids racing a running apply.

## Validation
```sh
node tests/output_projection.test.js
node tests/workspace_projection.test.js
python3 tests/ipc_contract.py
```
Mock tests do not establish Wayland surface migration or actual special toggle behavior. Runtime gate: focused vs selected output, all screens removed/reintroduced, name mapping, Wayland handle mapping across workspace moves, keyboard focus and popup migration, notifications on selected output, saved wallpaper restore with disconnected output/replug and backend timeout. No real QML/Hyprland or native backend launched during static tests.
