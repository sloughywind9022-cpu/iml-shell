# M2.1 — Canonical workspace projection

Quickshell.Hyprland.workspaces and focusedMonitor/focusedWorkspace remain the single source of truth. No polling, extra IPC reader, or independent workspace cache. The service exposes the existing raw ObjectModel plus a read-only projection and ID model. IDs stay numeric (including negative named/special IDs); null signals absent focus; display names do not become identifiers.

Projection fields: id, name, kind (numeric/named/special), label, monitorName, onFocusedMonitor, focused, active, urgent, windowCount/occupied (null when unavailable), canActivate. Sort regular positive IDs numerically, then named lexicographically, then special. Keep all monitors visible for now; per-monitor panel policy is M2.2. Empty, occupied, active-on-other-monitor, and urgent are distinct. Special names use a compact S: label and are informational in M2.1; do not dispatch them as ordinary workspaces. Explicit special toggle and monitor targeting require runtime validation.

Click activates an existing regular workspace via Quickshell's workspace.activate() (submission, not confirmation). Scroll wraps between existing regular workspaces of the focused monitor only; no creation of missing workspaces. If the monitor/current workspace is unknown, do nothing. A stable ID list avoids rebuilding delegates on status-only updates. No hardcoded workspace count.

Static test: `node tests/workspace_projection.test.js`. Runtime (deferred): named/special workspace behavior, actual Lua-mode dispatch, dynamic creation/removal, empty vs occupied, focus across outputs, urgency, delegate updates during rapid cycling. No additional backend or WM integration introduced.
