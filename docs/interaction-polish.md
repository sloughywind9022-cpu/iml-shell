# M4.1 — Interaction polish
- Launcher: start typing on open; Enter launches first match. Down transfers focus to the first result, arrows move selection, Home/End jump, Enter activates selected result, Up in first row returns to search, Escape closes. No match means no activation. Tab can focus the grid.
- Dashboard: no actions during close animation; close visibility follows the 200 ms scale transition.
- Control Center: hover close checks actual hover/pinned state; restart/shutdown require one explicit confirmation, cancelled on close or category switch. Confirmation scrolls into view where space permits. Sleep/logout retain existing behavior.
- Backends, IPC, monitor routing and settings schema unchanged.
- Automated checks use pure JS policy, static QML wiring and fake action transport; do not execute system power actions.
- Runtime gate: verify search/grid focus and Escape, narrow/tall layouts, keyboard repeat, rapid open/close, hover across side/stacked popup, pinned behavior, cancel/reopen confirmation, busy handling, no focus capture by unrelated windows. Do not confirm a real shutdown/reboot during routine UI testing; use a disposable VM or a stub.
