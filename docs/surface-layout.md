# M3.3 — Surface decomposition and responsive layout
Baseline: local M3.2 applied on main 0268623. Backend and IPC routes unchanged.
- Dashboard surface owns open/close, fade, focus and output availability. DashboardContent owns visual layout; standard split view; compact Apps/System tabs; footer scrolls horizontally if needed. Reopen cancels old hide timer; output loss clears open/fading state.
- ControlCenter surface owns anchoring, hover/pin integration and power confirmation. ControlCenterContent owns panel scroll content. Wide output: original side popup; narrow or short output: replace main card with subpopup, explicit Back. Screen geometry caps height/width.
- QuickPopup supports height limit and scroll; device actions unchanged.
- Wallpaper selector uses output geometry, adaptive grid; monitor target, IPC and input mask unchanged.
- Launcher adapts grid column count; left TopBar island scrolls when content would overlap clock/bell. Existing workspace and logo behavior unchanged. Extremely narrow right/center tray overflow and notification layout not addressed here.
- No new dependencies. Static tests cover geometry and source contracts, not actual window-manager placement, shader drawing, accessibility or focus behavior.
- Runtime gate: 1920x1080 and 1024x768, 768-wide compact popup, multiple output switch, focus/Escape, reopen while fading, wallpaper apply target and scroll/hover. Do not test destructive power actions on the host.
