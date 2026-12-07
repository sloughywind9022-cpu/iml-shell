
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
    
    readonly property string libraryDirectory:
    dataHome + "/iml-shell/wallpapers"
    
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
    
    // Backend
    readonly property string executable:
    homeDirectory + "/.local/bin/iml-hyprpaper"
    
    readonly property var backendArguments: [
        "--config",
        backendConfigFile
    ]
    
    // IPC
    readonly property string ipcExecutable:
    configHome
    + "/iml-shell/services/Wallpaper/IPC/helper/hyprpaper-ipc"
    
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
