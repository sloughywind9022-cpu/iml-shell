
import QtQuick
import Quickshell

QtObject {
    id: config
    
    // Identity
    readonly property string serviceName: "ImL Wallpaper Service"
    readonly property string backendName: "hyprpaper"
    readonly property string instanceId: "iml-wallpaper"
    
    // Environment
    readonly property string homeDirectory:
    Quickshell.env("HOME") ?? ""
    
    readonly property string configHome:
    Quickshell.env("XDG_CONFIG_HOME")
    ?? (homeDirectory + "/.config")
    
    readonly property string dataHome:
    Quickshell.env("XDG_DATA_HOME")
    ?? (homeDirectory + "/.local/share")
    
    readonly property string stateHome:
    Quickshell.env("XDG_STATE_HOME")
    ?? (homeDirectory + "/.local/state")
    
    // ImL directories
    readonly property string serviceConfigDirectory:
    configHome + "/iml-shell/wallpaper"
    
    // User-facing wallpaper library. Keep legacy paths readable for saved assignments.
    readonly property string libraryDirectory:
    homeDirectory ? homeDirectory + "/Pictures/Wallpapers" : ""

    readonly property string legacyLibraryDirectory:
    dataHome ? dataHome + "/iml-shell/wallpapers" : ""
    
    readonly property string stateDirectory:
    stateHome + "/iml-shell/wallpaper"
    
    // Files
    readonly property string backendConfigFile:
    serviceConfigDirectory + "/hyprpaper.conf"
    
    readonly property string persistenceFile:
    stateDirectory + "/state.json"
    
    // Wallpaper library
    readonly property var supportedExtensions: [
        "png",
        "jpg",
        "jpeg",
        "webp",
        "bmp",
        "avif"
    ]
    
    // Package-owned tools are separate from user-owned development binaries.
    readonly property bool packaged: Quickshell.shellDir === "/usr/share/iml-shell"

    // Backend
    readonly property string executable:
    packaged ? "/usr/lib/iml-shell/iml-hyprpaper"
    : homeDirectory + "/.local/bin/iml-hyprpaper"
    
    readonly property var backendArguments: [
        "--config",
        backendConfigFile
    ]
    
    // IPC
    readonly property string ipcExecutable:
    packaged ? "/usr/lib/iml-shell/hyprpaper-ipc"
    : Quickshell.shellDir + "/services/Wallpaper/IPC/helper/hyprpaper-ipc"
    
    readonly property string defaultFitMode: "cover"
    
    // Default behavior
    readonly property bool randomEnabled: false
    readonly property bool recursiveLibraryScan: true
    readonly property bool multimonitorEnabled: true
    
    // Persistence
    readonly property bool persistenceEnabled: true
    
    // Diagnostics
    readonly property bool debugLogging: false
}
