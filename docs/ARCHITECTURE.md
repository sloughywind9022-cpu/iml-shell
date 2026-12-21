# IMMORTAL-SHELL

-- Structures --
iml-shell/
├── README.md
├── android-bridge
│   └── iml-bridge.py
├── assets
│   ├── fonts
│   ├── icons
│   ├── images
│   ├── sounds
│   └── wallpapers
├── components
│   ├── Buttons
│   ├── Cards
│   ├── Icons
│   ├── Indicators
│   ├── Popups
│   ├── Sliders
│   └── Widgets
├── config
│   ├── Animations.qml
│   ├── Defaults.qml
│   ├── Monitors.qml
│   ├── Session.qml
│   ├── Settings.qml
│   ├── Theme.qml
│   └── qmldir
├── core
│   ├── ErrorHandler.qml
│   ├── Logger.qml
│   ├── ModuleManager.qml
│   ├── SessionManager.qml
│   ├── Shell.qml
│   └── StateManager.qml
├── docs
│   ├── ARCHITECTURE.md
│   ├── DEVELOPMENT.md
│   ├── SERVICES.md
│   ├── SESSION.md
│   ├── THEMING.md
│   ├── hardware-compatibility.md
│   └── keybindsetting.md
├── iml hyprpaper modified
│   ├── executable
│   │   └── iml-hyprpaper
│   └── iml-hyprpaper
│   ├── CMakeLists.txt
│   ├── LICENSE
│   ├── README.md
│   ├── VERSION
│   ├── flake.lock
│   ├── flake.nix
│   ├── hw-protocols
│   │   ├── hyprpaper_core-server.cpp
│   │   ├── hyprpaper_core-server.hpp
│   │   ├── hyprpaper_core-spec.hpp
│   │   └── hyprpaper_core.xml
│   ├── nix
│   │   ├── default.nix
│   │   └── overlays.nix
│   ├── protocols
│   │   ├── cursor-shape-v1.cpp
│   │   ├── cursor-shape-v1.hpp
│   │   ├── fractional-scale-v1.cpp
│   │   ├── fractional-scale-v1.hpp
│   │   ├── linux-dmabuf-v1.cpp
│   │   ├── linux-dmabuf-v1.hpp
│   │   ├── tablet-v2.cpp
│   │   ├── tablet-v2.hpp
│   │   ├── viewporter.cpp
│   │   ├── viewporter.hpp
│   │   ├── wayland.cpp
│   │   ├── wayland.hpp
│   │   ├── wlr-layer-shell-unstable-v1.cpp
│   │   ├── wlr-layer-shell-unstable-v1.hpp
│   │   ├── wlr-layer-shell-unstable-v1.xml
│   │   ├── xdg-shell.cpp
│   │   └── xdg-shell.hpp
│   ├── src
│   │   ├── config
│   │   │   ├── ConfigManager.cpp
│   │   │   ├── ConfigManager.hpp
│   │   │   ├── WallpaperMatcher.cpp
│   │   │   └── WallpaperMatcher.hpp
│   │   ├── defines.hpp
│   │   ├── helpers
│   │   │   ├── GlobalState.hpp
│   │   │   ├── Logger.hpp
│   │   │   └── Memory.hpp
│   │   ├── ipc
│   │   │   ├── HyprlandSocket.cpp
│   │   │   ├── HyprlandSocket.hpp
│   │   │   ├── IPC.cpp
│   │   │   └── IPC.hpp
│   │   ├── main.cpp
│   │   └── ui
│   │   ├── UI.cpp
│   │   └── UI.hpp
│   └── systemd
│   └── hyprpaper.service.in
├── packaging
│   ├── PKGBUILD
│   ├── files.list
│   └── iml-shell.install
├── scripts
│   ├── iml-ctl
│   ├── iml-diagnostics
│   ├── iml-reload
│   ├── iml-safemode
│   └── iml-session
├── services
│   ├── Audio
│   │   └── Audio.qml
│   ├── Battery
│   │   └── Battery.qml
│   ├── Bluetooth
│   │   └── Bluetooth.qml
│   ├── Bridge
│   │   └── Bridge.qml
│   ├── Hyprland
│   │   ├── Hyprland.qml
│   │   ├── Monitor.qml
│   │   ├── Window.qml
│   │   └── Workspace.qml
│   ├── Media
│   │   └── Media.qml
│   ├── Network
│   │   └── Network.qml
│   ├── Notifications
│   │   ├── NotificationCenter.qml
│   │   └── Notifications.qml
│   ├── Power
│   │   ├── Inhibit.qml
│   │   ├── Power.qml
│   │   └── PowerActions.qml
│   ├── System
│   │   ├── Brightness.qml
│   │   ├── CPU.qml
│   │   ├── GPU.qml
│   │   ├── Hardware.js
│   │   ├── Memory.qml
│   │   ├── Storage.qml
│   │   ├── Temperature.qml
│   │   └── Uptime.qml
│   └── Wallpaper
│   ├── IPC
│   │   ├── generated
│   │   │   ├── hyprpaper_core-client.cpp
│   │   │   ├── hyprpaper_core-client.hpp
│   │   │   ├── hyprpaper_core-server.cpp
│   │   │   ├── hyprpaper_core-server.hpp
│   │   │   ├── hyprpaper_core-spec.hpp
│   │   │   ├── hyprpaper_core.cpp
│   │   │   └── hyprpaper_core.hpp
│   │   ├── helper
│   │   │   ├── hyprpaper-ipc
│   │   │   └── main.cpp
│   │   └── protocol
│   │   └── hyprpaper_core.xml
│   ├── WallpaperApply.qml
│   ├── WallpaperBackend.qml
│   ├── WallpaperBackendConfig.qml
│   ├── WallpaperConfig.qml
│   ├── WallpaperLibrary.qml
│   ├── WallpaperManager.qml
│   ├── WallpaperMonitor.qml
│   ├── WallpaperRandom.qml
│   ├── WallpaperService.qml
│   └── WallpaperState.qml
├── shell.qml
├── surfaces
│   ├── ControlCenter
│   │   ├── ControlCenter.qml
│   │   ├── controls
│   │   │   ├── AudioControl.qml
│   │   │   ├── BrightnessControl.qml
│   │   │   └── PowerControl.qml
│   │   ├── tiles
│   │   │   ├── AudioTile.qml
│   │   │   ├── BatteryTile.qml
│   │   │   ├── BluetoothControl.qml
│   │   │   └── NetworkControl.qml
│   │   └── views
│   │   ├── QuickActions.qml
│   │   ├── QuickPopup.qml
│   │   ├── QuickSettings.qml
│   │   └── popups
│   │   ├── AudioDeviceRow.qml
│   │   ├── AudioPopup.qml
│   │   ├── BatteryPopup.qml
│   │   ├── BluetoothPopup.qml
│   │   ├── NetworkPopup.qml
│   │   └── PopupToggle.qml
│   ├── Dashboard
│   │   ├── Dashboard.qml
│   │   ├── NetworkPanel.qml
│   │   ├── Overview.qml
│   │   └── ResourcePanel.qml
│   ├── Launcher
│   │   ├── AppGrid.qml
│   │   ├── Launcher.qml
│   │   ├── SearchBar.qml
│   │   └── SearchResults.qml
│   ├── MediaCenter
│   │   ├── AlbumArt.qml
│   │   ├── Lyrics.qml
│   │   ├── MediaCenter.qml
│   │   └── Player.qml
│   ├── OSD
│   │   ├── BrightnessOSD.qml
│   │   ├── MicrophoneOSD.qml
│   │   ├── OSD.qml
│   │   └── VolumeOSD.qml
│   ├── TopBar
│   │   ├── CenterSection.qml
│   │   ├── LeftSection.qml
│   │   ├── RightSection.qml
│   │   ├── TopBar.qml
│   │   ├── Tray.qml
│   │   └── WindowTitle.qml
│   └── Wallpaper
│   └── WallpaperSelector.qml
├── system
│   ├── environment
│   │   └── iml-session.conf
│   ├── session
│   │   └── iml-shell.desktop
│   └── systemd
│   ├── iml-panel.service
│   └── iml-shell.service
├── tests
│   └── hardware_probe.test.js
└── wallpaper
└── hyprpaper.conf

68 directories, 165 files
