# IMMORTAL-SHELL: v0.1.7444-rev5-5.1
This project should be able to run normally after v1.0
For now this just a concept, can only run local and some of its services might not run normally

«⚠️ Compatibility Notice

ImL Shell is currently under active development and is primarily tested on the developer's own system.

It might not run normally on other devices or configurations. Some features may require additional dependencies, specific system configurations, or manual adjustments.

Expect bugs, incomplete features, and breaking changes.»

Build with:
quickshell: 0.3.2
hyprland.lua
-- Structures --
iml-shell/
├── README.md
├── assets
│ ├── fonts
│ ├── icons
│ ├── images
│ ├── sounds
│ └── wallpapers
├── components
│ ├── Buttons
│ ├── Cards
│ ├── Icons
│ ├── Indicators
│ ├── Popups
│ ├── Sliders
│ └── Widgets
├── config
│ ├── Animations.qml
│ ├── Defaults.qml
│ ├── Monitors.qml
│ ├── Session.qml
│ ├── Settings.qml
│ ├── Theme.qml
│ └── qmldir
├── core
│ ├── ErrorHandler.qml
│ ├── Logger.qml
│ ├── ModuleManager.qml
│ ├── SessionManager.qml
│ ├── Shell.qml
│ └── StateManager.qml
├── docs
│ ├── ARCHITECTURE.md
│ ├── DEVELOPMENT.md
│ ├── SERVICES.md
│ ├── SESSION.md
│ └── THEMING.md
│ └── keybindsetting.md
├── packaging
│ ├── PKGBUILD
│ ├── files.list
│ └── iml-shell.install
├── scripts
│ ├── iml-ctl
│ ├── iml-diagnostics
│ ├── iml-reload
│ ├── iml-safemode
│ └── iml-session
├── services
│ ├── Audio
│ │ └── Audio.qml
│ ├── Battery
│ │ └── Battery.qml
│ ├── Bluetooth
│ │ └── Bluetooth.qml
│ ├── Hyprland
│ │ ├── Hyprland.qml
│ │ ├── Monitor.qml
│ │ ├── Window.qml
│ │ └── Workspace.qml
│ ├── Media
│ │ └── Media.qml
│ ├── Network
│ │ └── Network.qml
│ ├── Notifications
│ │ ├── NotificationCenter.qml
│ │ └── Notifications.qml
│ ├── Power
│ │ ├── Inhibit.qml
│ │ ├── Power.qml
│ │ └── PowerActions.qml
│ ├── System
│ │ ├── Brightness.qml
│ │ ├── CPU.qml
│ │ ├── GPU.qml
│ │ ├── Memory.qml
│ │ ├── Storage.qml
│ │ ├── Temperature.qml
│ │ └── Uptime.qml
│ └── Wallpaper
│ ├── IPC
│ │ ├── generated
│ │ │ ├── hyprpaper_core-client.cpp
│ │ │ ├── hyprpaper_core-client.hpp
│ │ │ ├── hyprpaper_core-server.cpp
│ │ │ ├── hyprpaper_core-server.hpp
│ │ │ ├── hyprpaper_core-spec.hpp
│ │ │ ├── hyprpaper_core.cpp
│ │ │ └── hyprpaper_core.hpp
│ │ ├── helper
│ │ │ ├── hyprpaper-ipc
│ │ │ └── main.cpp
│ │ └── protocol
│ │ └── hyprpaper_core.xml
│ ├── WallpaperApply.qml
│ ├── WallpaperBackend.qml
│ ├── WallpaperBackendConfig.qml
│ ├── WallpaperConfig.qml
│ ├── WallpaperLibrary.qml
│ ├── WallpaperManager.qml
│ ├── WallpaperMonitor.qml
│ ├── WallpaperRandom.qml
│ ├── WallpaperService.qml
│ └── WallpaperState.qml
├── shell.qml
├── surfaces
│ ├── ControlCenter
│ │ ├── AudioControl.qml
│ │ ├── BluetoothControl.qml
│ │ ├── BrightnessControl.qml
│ │ ├── ControlCenter.qml
│ │ ├── NetworkControl.qml
│ │ ├── PowerControl.qml
│ │ └── QuickPopup.qml
│ ├── Dashboard
│ │ ├── Dashboard.qml
│ │ ├── NetworkPanel.qml
│ │ ├── Overview.qml
│ │ ├── ResourcePanel.qml
│ │ └── StoragePanel.qml
│ ├── Launcher
│ │ ├── AppGrid.qml
│ │ ├── Launcher.qml
│ │ ├── SearchBar.qml
│ │ └── SearchResults.qml
│ ├── MediaCenter
│ │ ├── AlbumArt.qml
│ │ ├── Lyrics.qml
│ │ ├── MediaCenter.qml
│ │ └── Player.qml
│ ├── OSD
│ │ ├── BrightnessOSD.qml
│ │ ├── MicrophoneOSD.qml
│ │ ├── OSD.qml
│ │ └── VolumeOSD.qml
│ ├── TopBar
│ │ ├── CenterSection.qml
│ │ ├── LeftSection.qml
│ │ ├── RightSection.qml
│ │ ├── TopBar.qml
│ │ ├── Tray.qml
│ │ └── WindowTitle.qml
│ └── Wallpaper
│ └── WallpaperSelector.qml
├── system
│ ├── environment
│ │ └── iml-session.conf
│ ├── session
│ │ └── iml-shell.desktop
│ └── systemd
│ ├── iml-panel.service
│ └── iml-shell.service
└── wallpaper
└── hyprpaper.conf

49 directories, 104 files

